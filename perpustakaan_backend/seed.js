const { get, all, run, initDB } = require('./src/config/database');

async function main() {
  await initDB();
  const members = await all('SELECT m.*, u.email FROM members m JOIN users u ON m.user_id = u.id');
  console.log('Semua member:');
  members.forEach(m => console.log(`ID: ${m.id} | Kode: ${m.member_code} | Email: ${m.email}`));
}

main();