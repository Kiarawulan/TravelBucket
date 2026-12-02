const { createClient } = require('@supabase/supabase-js');

module.exports = async function requireAdmin(req, res, next) {
  const token = req.get('authorization')?.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!token) return res.status(401).json({ error: 'Login admin diperlukan.' });

  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_ANON_KEY;
  if (!url || !key) return res.status(503).json({ error: 'Supabase belum dikonfigurasi.' });

  try {
    const client = createClient(url, key, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
      global: { headers: { Authorization: `Bearer ${token}` } }
    });
    const { data: authData, error: authError } = await client.auth.getUser(token);
    if (authError || !authData.user) return res.status(401).json({ error: 'Sesi login tidak valid.' });

    const { data: profile, error: profileError } = await client
      .from('profiles')
      .select('role')
      .eq('id', authData.user.id)
      .maybeSingle();
    if (profileError) return res.status(403).json({ error: 'Role admin belum tersedia.' });
    if (profile?.role !== 'admin') return res.status(403).json({ error: 'Akses khusus admin.' });

    req.supabase = client;
    req.user = authData.user;
    next();
  } catch (error) {
    next(error);
  }
};
