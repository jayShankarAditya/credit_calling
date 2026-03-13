const sql = require('mssql');

const config = {
  user: 'sa',
  password: 'hdfcbank123$',
  server: 'localhost',
  port: 1433,
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
};

async function setupDatabase() {
  let pool;
  try {
    // Connect to master to create database
    pool = await sql.connect(config);
    console.log('Connected to SQL Server.');

    // Create database
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'CreditCallingDB')
        CREATE DATABASE CreditCallingDB
    `);
    console.log('Database CreditCallingDB ready.');

    await pool.close();

    // Reconnect to the new database
    pool = await sql.connect({ ...config, database: 'CreditCallingDB' });

    // Create reports table
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'reports')
      CREATE TABLE reports (
        id INT IDENTITY(1,1) PRIMARY KEY,
        proposal_id NVARCHAR(50) NOT NULL UNIQUE,
        cust_id NVARCHAR(50) NOT NULL,
        customer_name NVARCHAR(200) NOT NULL,
        business_segment NVARCHAR(100),
        phone_number NVARCHAR(20),
        pan_no NVARCHAR(20),
        start_date DATE,
        end_date DATE,
        status NVARCHAR(20) DEFAULT 'DRAFTED',
        created_at DATETIME DEFAULT GETDATE(),
        updated_at DATETIME DEFAULT GETDATE()
      )
    `);
    console.log('Table "reports" created.');

    // Create account_details table
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'account_details')
      CREATE TABLE account_details (
        id INT IDENTITY(1,1) PRIMARY KEY,
        report_id INT NOT NULL,
        account_number NVARCHAR(50) NOT NULL,
        type_of_account NVARCHAR(100) NOT NULL,
        account_limit DECIMAL(18,2) NULL,
        original_limit DECIMAL(18,2) NULL,
        FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
      )
    `);
    console.log('Table "account_details" created.');

    // Create company_names table
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'company_names')
      CREATE TABLE company_names (
        id INT IDENTITY(1,1) PRIMARY KEY,
        report_id INT NOT NULL,
        company_name NVARCHAR(200) NOT NULL,
        FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
      )
    `);
    console.log('Table "company_names" created.');

    // Create sister_company_names table
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'sister_company_names')
      CREATE TABLE sister_company_names (
        id INT IDENTITY(1,1) PRIMARY KEY,
        report_id INT NOT NULL,
        company_name NVARCHAR(200) NOT NULL,
        FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
      )
    `);
    console.log('Table "sister_company_names" created.');

    // Seed data — check if data already exists
    const existing = await pool.request().query('SELECT COUNT(*) as cnt FROM reports');
    if (existing.recordset[0].cnt > 0) {
      console.log('Data already seeded. Skipping.');
      await pool.close();
      return;
    }

    // Insert sample reports
    const reports = [
      { proposalId: 'PROP1001', custId: 'CUST5001', name: 'Amar Industries Pvt. Ltd.', segment: 'Manufacturing', phone: '+91 9800000000', pan: 'AABCI1234A', status: 'COMPLETED' },
      { proposalId: 'PROP1002', custId: 'CUST5002', name: 'TechVision Solutions', segment: 'IT Services',  phone: '+91 9800111111', pan: 'BBTCS5678B', status: 'DRAFTED' },
      { proposalId: 'PROP1003', custId: 'CUST5003', name: 'GreenLeaf Enterprises', segment: 'Retail', phone: '+91 9800222222', pan: 'CCGLE9012C', status: 'FAILED' },
      { proposalId: 'PROP1004', custId: 'CUST5004', name: 'Skyline Constructions', segment: 'Finance', phone: '+91 9800333333', pan: 'DDSKC3456D', status: 'COMPLETED' },
      { proposalId: 'PROP1005', custId: 'CUST5005', name: 'Bright Future Ltd.', segment: 'Healthcare', phone: '+91 9800444444', pan: 'EEBFL7890E', status: 'DRAFTED' },
      { proposalId: 'PROP1006', custId: 'CUST5006', name: 'Pinnacle Trading Co.', segment: 'Manufacturing', phone: '+91 9800555555', pan: 'FFPTC2345F', status: 'FAILED' },
      { proposalId: 'PROP1007', custId: 'CUST5007', name: 'Nova Innovations', segment: 'IT Services', phone: '+91 9800666666', pan: 'GGNOI6789G', status: 'COMPLETED' },
      { proposalId: 'PROP1008', custId: 'CUST5008', name: 'Silverline Exports', segment: 'Retail', phone: '+91 9800777777', pan: 'HHSLE1234H', status: 'DRAFTED' },
      { proposalId: 'PROP1009', custId: 'CUST5009', name: 'Apex Manufacturing', segment: 'Finance', phone: '+91 9800888888', pan: 'IIAPM5678I', status: 'FAILED' },
      { proposalId: 'PROP1010', custId: 'CUST5010', name: 'Goldstar Retail', segment: 'Healthcare', phone: '+91 9800999999', pan: 'JJGSR9012J', status: 'COMPLETED' },
    ];

    for (const r of reports) {
      const result = await pool.request()
        .input('proposalId', sql.NVarChar, r.proposalId)
        .input('custId', sql.NVarChar, r.custId)
        .input('name', sql.NVarChar, r.name)
        .input('segment', sql.NVarChar, r.segment)
        .input('phone', sql.NVarChar, r.phone)
        .input('pan', sql.NVarChar, r.pan)
        .input('startDate', sql.Date, new Date('2024-12-22'))
        .input('endDate', sql.Date, new Date('2025-12-21'))
        .input('status', sql.NVarChar, r.status)
        .query(`
          INSERT INTO reports (proposal_id, cust_id, customer_name, business_segment, phone_number, pan_no, start_date, end_date, status)
          VALUES (@proposalId, @custId, @name, @segment, @phone, @pan, @startDate, @endDate, @status);
          SELECT SCOPE_IDENTITY() AS id;
        `);

      const reportId = result.recordset[0].id;

      // Add account details for each report
      const accountTypes = ['Saving Account', 'Over Draft Account', 'Current Account', 'Current Account'];
      for (let i = 0; i < accountTypes.length; i++) {
        const hasLimit = i !== 1; // Over Draft has no limit
        await pool.request()
          .input('reportId', sql.Int, reportId)
          .input('accountNumber', sql.NVarChar, '2434343434343')
          .input('typeOfAccount', sql.NVarChar, accountTypes[i])
          .input('accountLimit', sql.Decimal(18, 2), hasLimit ? 200000 : null)
          .input('originalLimit', sql.Decimal(18, 2), hasLimit ? 150000 : null)
          .query(`
            INSERT INTO account_details (report_id, account_number, type_of_account, account_limit, original_limit)
            VALUES (@reportId, @accountNumber, @typeOfAccount, @accountLimit, @originalLimit)
          `);
      }

      // Add company names
      const companies = ['Clover Infotech Pvt. Ltd.', 'Wipro Technologies', 'Infosys BPO Ltd.', 'TCS Digital'];
      for (const c of companies) {
        await pool.request()
          .input('reportId', sql.Int, reportId)
          .input('companyName', sql.NVarChar, c)
          .query('INSERT INTO company_names (report_id, company_name) VALUES (@reportId, @companyName)');
      }

      // Add sister company names
      const sisters = ['Clover Academy', 'Clover Solutions'];
      for (const s of sisters) {
        await pool.request()
          .input('reportId', sql.Int, reportId)
          .input('companyName', sql.NVarChar, s)
          .query('INSERT INTO sister_company_names (report_id, company_name) VALUES (@reportId, @companyName)');
      }
    }

    console.log('Seeded 10 reports with accounts and companies.');
    await pool.close();
    console.log('Database setup complete!');
  } catch (err) {
    console.error('Database setup error:', err.message);
    if (pool) await pool.close();
    process.exit(1);
  }
}

setupDatabase();
