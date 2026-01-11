import mysql from 'mysql2/promise';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import dotenv from 'dotenv';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function initTicketsTables() {
    let connection;

    try {
        connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            port: process.env.DB_PORT || 3306,
            user: process.env.DB_USER || 'bdqm',
            password: process.env.DB_PASSWORD || 'bdqm',
            database: process.env.DB_NAME || 'bdqm',
            multipleStatements: true
        });

        console.log('Connected to MySQL database');

        const sqlFilePath = path.join(__dirname, '..', 'database', 'create-tickets-tables.sql');
        const sql = fs.readFileSync(sqlFilePath, 'utf8');

        console.log('Executing SQL script...');
        await connection.query(sql);

        console.log('✓ Tickets tables created successfully');

        const [tables] = await connection.query(`
      SELECT TABLE_NAME
      FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = ?
      AND TABLE_NAME IN ('users', 'tickets', 'ticket_incidents', 'ticket_comments', 'ticket_documents', 'ticket_history', 'kpis', 'rpa_jobs', 'validation_rules')
    `, [process.env.DB_NAME || 'bdqm']);

        console.log('\nCreated tables:');
        tables.forEach(row => {
            console.log(`  - ${row.TABLE_NAME}`);
        });

    } catch (error) {
        console.error('Error:', error.message);
        process.exit(1);
    } finally {
        if (connection) {
            await connection.end();
        }
    }
}

initTicketsTables();
