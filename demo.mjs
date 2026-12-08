import { createClient } from '@supabase/supabase-js';

// 1. Paste your Project URL and anon/public key inside the quotes below
const SUPABASE_URL = 'https://gbeoysvvnwgiwiiaeybm.supabase.co';
;
const SUPABASE_KEY = 'sb_publishable_AM8sMUl65omFnoIOVzXphg_og0h--gV';

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);

async function sendDataToSupabase() {
  const newGasEntry = {
    station_name: 'Costco Gas - Signal Hill',
    price_per_gallon: 4.35,
    gallons: 14.8,
  };

  console.log('Sending new entry from VS Code to Supabase...', newGasEntry);

  // SEND (INSERT) DATA
  const { data, error } = await supabase
    .from('gas_logs')
    .insert([newGasEntry])
    .select();

  if (error) {
    console.error('Failed to send data:', error.message);
    return;
  }

  console.log('\nSuccess! Supabase saved and returned this row:');
  console.table(data);
}

sendDataToSupabase();

async function getDataFromSupabase() {
  const { data, error } = await supabase
    .from('gas_logs')
    .select('*')
    .order('id', { ascending: false })   // newest first; remove if your table has no id column
    .limit(10);

  if (error) {
    console.error('Failed to retrieve data:', error.message);
    return;
  }

  console.log('\nLatest rows in gas_logs:');
  console.table(data);
}

async function main() {
  await sendDataToSupabase();
  await getDataFromSupabase();
}

main();