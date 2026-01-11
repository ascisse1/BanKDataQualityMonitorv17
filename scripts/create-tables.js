import mysql from 'mysql2/promise';
import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
import dotenv from 'dotenv';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables
dotenv.config({ path: join(__dirname, '..', '.env') });

async function createTables() {
    console.log('╔═══════════════════════════════════════════════════════════╗');
    console.log('║   Creating MySQL Database Tables                          ║');
    console.log('╚═══════════════════════════════════════════════════════════╝\n');

    const config = {
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || '3306'),
        user: process.env.DB_USER || 'bdqm',
        password: process.env.DB_PASSWORD || 'bdqm',
        database: process.env.DB_NAME || 'bdqm',
        multipleStatements: true
    };

    console.log('🔌 Connecting to MySQL server...');
    console.log(`   Host: ${config.host}:${config.port}`);
    console.log(`   Database: ${config.database}`);
    console.log(`   User: ${config.user}\n`);

    let connection;
    try {
        connection = await mysql.createConnection(config);
        console.log('✅ Connected to MySQL server\n');

        // Read the SQL file
        const sqlFile = join(__dirname, '..', 'backend-java', 'src', 'main', 'resources', 'db', 'migration', 'V5__data_quality_tables.sql');
        console.log('📄 Reading SQL migration file...');
        console.log(`   File: ${sqlFile}\n`);

        const sql = readFileSync(sqlFile, 'utf8');

        console.log('🔨 Creating tables...');
        await connection.query(sql);
        console.log('✅ Tables created successfully!\n');

        // Verify tables were created
        console.log('🔍 Verifying tables...');
        const [tables] = await connection.query('SHOW TABLES');
        console.log(`✅ Found ${tables.length} tables:\n`);
        tables.forEach(table => {
            const tableName = Object.values(table)[0];
            console.log(`   ✓ ${tableName}`);
        });

        console.log('\n╔═══════════════════════════════════════════════════════════╗');
        console.log('║   ✅ Database initialization complete!                    ║');
        console.log('╚═══════════════════════════════════════════════════════════╝');

    } catch (error) {
        console.error('\n❌ Error:', error.message);
        if (error.code === 'ECONNREFUSED') {
            console.error('\n💡 Tip: Make sure MySQL server is running');
            console.error('   - Check if MySQL Docker container is running: docker ps');
            console.error('   - Or start MySQL service on your system');
        }
        process.exit(1);
    } finally {
        if (connection) {
            await connection.end();
        }
    }
}

createTables();
