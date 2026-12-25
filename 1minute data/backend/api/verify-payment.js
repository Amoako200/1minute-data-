// Vercel serverless: verify Paystack payment
import { createClient } from '@supabase/supabase-js';

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).end();
  const { reference } = req.body || {};
  const sk = process.env.PAYSTACK_SECRET_KEY;
  const r = await fetch(`https://api.paystack.co/transaction/verify/${reference}`, { headers: { Authorization: `Bearer ${sk}` } });
  const json = await r.json();
  if (!json.status || json.data?.status !== 'success') return res.status(400).json({ ok: false });
  // update order/payment in Supabase using service role
  const sb = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY);
  await sb.from('payments').update({ status: 'success', verified_at: new Date().toISOString() }).eq('reference', reference);
  await sb.from('orders').update({ payment_status: 'paid' }).eq('payment_reference', reference);
  res.json({ ok: true });
}
