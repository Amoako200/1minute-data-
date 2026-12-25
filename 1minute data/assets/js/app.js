// Shared config - replace with your Supabase/Paystack keys
window.APP_CONFIG = {
  SUPABASE_URL: "https://YOUR_PROJECT.supabase.co",
  SUPABASE_ANON_KEY: "YOUR_ANON_KEY",
  PAYSTACK_PUBLIC_KEY: "pk_live_754b80fdef3392176d04b4a64ec24b4ffa25fb34",
  TELEGRAM_CHANNEL: "https://t.me/",
  TELEGRAM_SUPPORT: "https://t.me/",
  WHATSAPP_SUPPORT: "https://wa.me/233000000000"
};
window.supabaseClient = null;
function initSupabase(){
  if(window.supabase && window.APP_CONFIG.SUPABASE_URL.indexOf("YOUR_")===-1){
    window.supabaseClient = window.supabase.createClient(window.APP_CONFIG.SUPABASE_URL, window.APP_CONFIG.SUPABASE_ANON_KEY);
  }
}
document.addEventListener('DOMContentLoaded', initSupabase);
function formatMoney(n){ return "GH₵ " + Number(n).toFixed(2); }
function genOrderCode(){ return "OD"+Date.now().toString().slice(-8); }
