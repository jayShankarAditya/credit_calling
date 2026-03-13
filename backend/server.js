const express = require('express');
const cors = require('cors');
const sql = require('mssql');

const app = express();
app.use(cors());
app.use(express.json());

const dbConfig = {
  user: 'sa',
  password: 'hdfcbank123$',
  server: 'localhost',
  port: 1433,
  database: 'CreditCallingDB',
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
  pool: {
    max: 10,
    min: 0,
    idleTimeoutMillis: 30000,
  },
};

let pool;

async function getPool() {
  if (!pool) {
    pool = await sql.connect(dbConfig);
  }
  return pool;
}

// ─── GET /api/reports ─── List all reports for dashboard
app.get('/api/reports', async (req, res) => {
  try {
    const db = await getPool();
    const { search } = req.query;

    let query = `
      SELECT proposal_id, cust_id, customer_name, business_segment, phone_number, status
      FROM reports
    `;

    if (search) {
      query += ` WHERE cust_id LIKE @search OR phone_number LIKE @search`;
    }

    query += ' ORDER BY id DESC';

    const request = db.request();
    if (search) {
      request.input('search', sql.NVarChar, `%${search}%`);
    }

    const result = await request.query(query);
    res.json(result.recordset);
  } catch (err) {
    console.error('GET /api/reports error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// ─── GET /api/reports/:proposalId ─── Get report detail with accounts & companies
app.get('/api/reports/:proposalId', async (req, res) => {
  try {
    const db = await getPool();
    const { proposalId } = req.params;

    // Get report
    const reportResult = await db.request()
      .input('proposalId', sql.NVarChar, proposalId)
      .query('SELECT * FROM reports WHERE proposal_id = @proposalId');

    if (reportResult.recordset.length === 0) {
      return res.status(404).json({ error: 'Report not found' });
    }

    const report = reportResult.recordset[0];

    // Get accounts
    const accountsResult = await db.request()
      .input('reportId', sql.Int, report.id)
      .query('SELECT * FROM account_details WHERE report_id = @reportId ORDER BY id');

    // Get company names
    const companiesResult = await db.request()
      .input('reportId', sql.Int, report.id)
      .query('SELECT * FROM company_names WHERE report_id = @reportId ORDER BY id');

    // Get sister company names
    const sistersResult = await db.request()
      .input('reportId', sql.Int, report.id)
      .query('SELECT * FROM sister_company_names WHERE report_id = @reportId ORDER BY id');

    res.json({
      proposalId: report.proposal_id,
      custId: report.cust_id,
      customerName: report.customer_name,
      businessSegment: report.business_segment,
      phoneNumber: report.phone_number,
      panNo: report.pan_no,
      startDate: report.start_date,
      endDate: report.end_date,
      status: report.status,
      accounts: accountsResult.recordset.map(a => ({
        id: a.id,
        accountNumber: a.account_number,
        typeOfAccount: a.type_of_account,
        accountLimit: a.account_limit,
        originalLimit: a.original_limit,
      })),
      companyNames: companiesResult.recordset.map(c => c.company_name),
      sisterCompanyNames: sistersResult.recordset.map(c => c.company_name),
    });
  } catch (err) {
    console.error('GET /api/reports/:proposalId error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// ─── POST /api/reports/:proposalId ─── Update report (draft or submit)
app.post('/api/reports/:proposalId', async (req, res) => {
  try {
    const db = await getPool();
    const { proposalId } = req.params;
    const { custId, customerName, panNo, startDate, endDate, status, accounts, companyNames, sisterCompanyNames } = req.body;

    // Update main report
    await db.request()
      .input('proposalId', sql.NVarChar, proposalId)
      .input('custId', sql.NVarChar, custId)
      .input('customerName', sql.NVarChar, customerName)
      .input('panNo', sql.NVarChar, panNo)
      .input('startDate', sql.Date, startDate ? new Date(startDate) : null)
      .input('endDate', sql.Date, endDate ? new Date(endDate) : null)
      .input('status', sql.NVarChar, status)
      .query(`
        UPDATE reports SET
          cust_id = @custId,
          customer_name = @customerName,
          pan_no = @panNo,
          start_date = @startDate,
          end_date = @endDate,
          status = @status,
          updated_at = GETDATE()
        WHERE proposal_id = @proposalId
      `);

    // Get report id
    const reportResult = await db.request()
      .input('proposalId', sql.NVarChar, proposalId)
      .query('SELECT id FROM reports WHERE proposal_id = @proposalId');

    if (reportResult.recordset.length === 0) {
      return res.status(404).json({ error: 'Report not found' });
    }

    const reportId = reportResult.recordset[0].id;

    // Update account limits
    if (accounts && accounts.length > 0) {
      for (const acc of accounts) {
        if (acc.id) {
          await db.request()
            .input('id', sql.Int, acc.id)
            .input('accountLimit', sql.Decimal(18, 2), acc.accountLimit)
            .input('originalLimit', sql.Decimal(18, 2), acc.originalLimit)
            .query(`
              UPDATE account_details SET
                account_limit = @accountLimit,
                original_limit = @originalLimit
              WHERE id = @id
            `);
        }
      }
    }

    // Update company names — replace all
    if (companyNames) {
      await db.request()
        .input('reportId', sql.Int, reportId)
        .query('DELETE FROM company_names WHERE report_id = @reportId');

      for (const name of companyNames) {
        await db.request()
          .input('reportId', sql.Int, reportId)
          .input('companyName', sql.NVarChar, name)
          .query('INSERT INTO company_names (report_id, company_name) VALUES (@reportId, @companyName)');
      }
    }

    // Update sister company names — replace all
    if (sisterCompanyNames) {
      await db.request()
        .input('reportId', sql.Int, reportId)
        .query('DELETE FROM sister_company_names WHERE report_id = @reportId');

      for (const name of sisterCompanyNames) {
        await db.request()
          .input('reportId', sql.Int, reportId)
          .input('companyName', sql.NVarChar, name)
          .query('INSERT INTO sister_company_names (report_id, company_name) VALUES (@reportId, @companyName)');
      }
    }

    res.json({ success: true, message: `Report ${status === 'SUBMITTED' ? 'submitted' : 'saved as draft'} successfully.` });
  } catch (err) {
    console.error('POST /api/reports/:proposalId error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// ─── Start server
const PORT = 3001;
app.listen(PORT, () => {
  console.log(`Credit Calling API running on http://localhost:${PORT}`);
});
