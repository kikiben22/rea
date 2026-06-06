const express = require('express');
const { WebSocketServer } = require('ws');
const { networkInterfaces } = require('os');
const app = express();
app.use(express.json());

// Stocke état de chaque lit
const lits = {};

// ── HTML Dashboard ────────────────────────────────────
const HTML = `<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>REA — Multi-Lits</title>
<style>
*{margin:0;padding:0;box-sizing:border-box}
body{background:#070d1a;color:#fff;font-family:'Segoe UI',sans-serif}

header{
  background:#0b1628;padding:14px 24px;
  border-bottom:2px solid #1a3a5c;
  display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px
}
header h1{font-size:1.05rem;color:#4fc3f7}
.meta{display:flex;gap:16px;align-items:center;font-size:.8rem;color:#90a4ae}
.dot{width:9px;height:9px;border-radius:50%;background:#f44336;display:inline-block;margin-right:5px}
.dot.ok{background:#00e676;animation:blink 1.5s infinite}
.chip{background:#1a3a5c;padding:3px 11px;border-radius:10px;color:#4fc3f7;font-size:.78rem}

@keyframes blink{0%,100%{opacity:1}50%{opacity:.3}}
@keyframes flash{0%,100%{box-shadow:0 0 40px rgba(244,67,54,.9)}50%{box-shadow:0 0 80px rgba(244,67,54,1)}}
@keyframes warn {0%,100%{box-shadow:0 0 18px rgba(255,152,0,.5)}50%{box-shadow:0 0 45px rgba(255,152,0,.9)}}

/* Bannière urgence globale */
.banner{
  display:none;background:#7f0000;padding:12px;
  text-align:center;font-weight:700;font-size:1rem;
  letter-spacing:1px;animation:flash .5s infinite;color:#fff
}

.grid{
  padding:20px;
  display:grid;
  grid-template-columns:repeat(auto-fill,minmax(270px,1fr));
  gap:16px
}

/* ── Carte lit ── */
.card{
  background:#0b1628;border-radius:12px;
  padding:18px;border:2px solid #1a3a5c;transition:border .3s
}
.card.repos    {border-color:#1a3a5c}
.card.mouvement{border-color:#ff9800;animation:warn  1s infinite}
.card.urgence  {border-color:#f44336;animation:flash .4s infinite}

/* En-tête carte */
.card-head{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:4px}
.lit-name{font-size:1.2rem;font-weight:700;color:#4fc3f7}
.badge{padding:4px 12px;border-radius:16px;font-size:.72rem;font-weight:700;white-space:nowrap}
.b-r{background:#1b5e20;color:#69f0ae}
.b-m{background:#e65100;color:#fff}
.b-u{background:#b71c1c;color:#fff}

/* Bracelet info */
.bracelet-row{
  display:flex;align-items:center;gap:8px;
  margin:8px 0 12px;
  background:#0a1525;border-radius:8px;padding:7px 10px
}
.bracelet-icon{font-size:1rem}
.bracelet-info{flex:1}
.bracelet-mac{font-size:.7rem;color:#546e7a;font-family:monospace}
.bracelet-ip {font-size:.7rem;color:#37474f}
.status-dot{
  width:8px;height:8px;border-radius:50%;
  background:#f44336;flex-shrink:0
}
.status-dot.on{background:#00e676;animation:blink 2s infinite}

/* Barre delta */
.bar-bg{background:#0a1525;border-radius:6px;height:8px;margin:10px 0;overflow:hidden}
.bar-fill{height:100%;border-radius:6px;transition:width .3s,background .3s;background:#00e676;width:0%}

/* Infos grille */
.infos{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin-top:8px}
.ib{background:#0a1525;border-radius:7px;padding:8px;text-align:center}
.ib .l{font-size:.64rem;color:#546e7a;margin-bottom:2px}
.ib .v{font-size:.9rem;font-weight:700}

/* Tableau relation */
.section{padding:0 20px 20px}
.section h3{color:#4fc3f7;margin-bottom:10px;font-size:.9rem}

.rel-table{width:100%;border-collapse:collapse;font-size:.82rem}
.rel-table th{
  background:#0b1628;padding:10px 14px;text-align:left;
  color:#4fc3f7;border-bottom:2px solid #1a3a5c
}
.rel-table td{
  padding:9px 14px;border-bottom:1px solid #11233a;vertical-align:middle
}
.rel-table tr:last-child td{border:none}
.rel-table tr:hover td{background:#0d1f38}
.mac-chip{
  font-family:monospace;font-size:.76rem;
  background:#112;padding:3px 8px;border-radius:6px;color:#90a4ae
}
.etat-badge{padding:3px 10px;border-radius:10px;font-size:.7rem;font-weight:700}

/* Log */
.log-box{background:#0b1628;border-radius:10px;border:1px solid #1a3a5c}
.log-list{max-height:180px;overflow-y:auto;padding:6px 14px}
.log-item{display:flex;gap:10px;padding:5px 0;border-bottom:1px solid #11233a;font-size:.78rem}
.log-item:last-child{border:none}
.t{color:#546e7a;min-width:70px;flex-shrink:0}
.lu{color:#ef5350}.lm{color:#ffa726}.li{color:#4fc3f7}.lr{color:#66bb6a}

.empty{text-align:center;padding:50px 20px;color:#546e7a;grid-column:1/-1}
</style>
</head>
<body>

<div class="banner" id="banner">⚠ URGENCE DÉTECTÉE DANS LE SERVICE !</div>

<header>
  <h1>🏥 SURVEILLANCE REA — Dashboard Multi-Lits</h1>
  <div class="meta">
    <span><span class="dot" id="dot"></span><span id="conn">Attente...</span></span>
    <span class="chip">🛏 <span id="nb">0</span> lit(s)</span>
    <span class="chip">⚠ <span id="total-al">0</span> alerte(s)</span>
  </div>
</header>

<!-- Grille des cartes lits -->
<div class="grid" id="grid">
  <div class="empty" id="empty">
    <h2 style="margin-bottom:8px">En attente des bracelets...</h2>
    <p>Allume les ESP32 — ils apparaîtront ici automatiquement</p>
  </div>
</div>

<!-- Tableau de relation Lit ↔ Bracelet -->
<div class="section">
  <h3>🔗 Relation Lit ↔ Bracelet</h3>
  <div style="overflow-x:auto;border-radius:10px;border:1px solid #1a3a5c">
    <table class="rel-table" id="rel-table">
      <thead>
        <tr>
          <th>Lit</th>
          <th>Bracelet MAC</th>
          <th>IP Bracelet</th>
          <th>État</th>
          <th>Alertes</th>
          <th>Dernière activité</th>
        </tr>
      </thead>
      <tbody id="rel-body"></tbody>
    </table>
  </div>
</div>

<!-- Journal -->
<div class="section">
  <h3>📋 Journal des événements</h3>
  <div class="log-box"><div class="log-list" id="log"></div></div>
</div>

<script>
const alertCounts = {};
const ctx = new (window.AudioContext||window.webkitAudioContext)();
let totalAlertes = 0;

function beep(f,d){
  const o=ctx.createOscillator(),g=ctx.createGain();
  o.connect(g);g.connect(ctx.destination);
  o.frequency.value=f;g.gain.value=0.3;
  o.start();o.stop(ctx.currentTime+d/1000);
}
function heure(){
  return new Date().toLocaleTimeString('fr-FR',{hour:'2-digit',minute:'2-digit',second:'2-digit'});
}
function addLog(msg,t){
  const l=document.getElementById('log');
  const d=document.createElement('div');
  d.className='log-item';
  d.innerHTML='<span class="t">'+heure()+'</span><span class="l'+t+'">'+msg+'</span>';
  l.prepend(d);
  if(l.children.length>100)l.lastChild.remove();
}

function etatBadgeHTML(etat){
  if(etat==='URGENCE')   return '<span class="etat-badge b-u">!! URGENCE !!</span>';
  if(etat==='MOUVEMENT') return '<span class="etat-badge b-m">MOUVEMENT</span>';
  return '<span class="etat-badge b-r">REPOS</span>';
}

function updateRelTable(data){
  const id = data.lit.replace(/\s/g,'_');
  let row = document.getElementById('row-'+id);
  if(!row){
    row = document.createElement('tr');
    row.id = 'row-'+id;
    document.getElementById('rel-body').appendChild(row);
  }
  row.innerHTML =
    '<td><b style="color:#4fc3f7">'+data.lit+'</b></td>'+
    '<td><span class="mac-chip">'+data.mac+'</span></td>'+
    '<td><span class="mac-chip">'+data.ip+'</span></td>'+
    '<td>'+etatBadgeHTML(data.etat)+'</td>'+
    '<td style="text-align:center"><b>'+(alertCounts[data.lit]||0)+'</b></td>'+
    '<td style="color:#546e7a">'+heure()+'</td>';
}

function updateCard(data){
  const {lit, etat, acc, gyr, mac, ip} = data;
  document.getElementById('empty').style.display='none';

  const sid = lit.replace(/\s/g,'_');
  let card = document.getElementById('c-'+sid);

  if(!card){
    card = document.createElement('div');
    card.id = 'c-'+sid;
    card.className = 'card repos';
    card.innerHTML =
      '<div class="card-head">'+
        '<span class="lit-name">'+lit+'</span>'+
        '<span class="badge b-r" id="badge-'+sid+'">REPOS</span>'+
      '</div>'+
      // Bracelet info row
      '<div class="bracelet-row">'+
        '<span class="bracelet-icon">⌚</span>'+
        '<div class="bracelet-info">'+
          '<div class="bracelet-mac" id="mac-'+sid+'">MAC : '+mac+'</div>'+
          '<div class="bracelet-ip"  id="ip-'+sid+'" >IP  : '+ip+'</div>'+
        '</div>'+
        '<div class="status-dot on" id="sdot-'+sid+'"></div>'+
      '</div>'+
      '<div class="bar-bg"><div class="bar-fill" id="bar-'+sid+'"></div></div>'+
      '<div class="infos">'+
        '<div class="ib"><div class="l">Accél. delta</div><div class="v" id="ac-'+sid+'">0</div></div>'+
        '<div class="ib"><div class="l">Gyro delta</div><div class="v" id="gy-'+sid+'">0</div></div>'+
        '<div class="ib"><div class="l">Alertes</div><div class="v" id="al-'+sid+'">0</div></div>'+
        '<div class="ib"><div class="l">Dernière alerte</div><div class="v" id="la-'+sid+'">—</div></div>'+
      '</div>';
    document.getElementById('grid').appendChild(card);
    alertCounts[lit] = 0;
    document.getElementById('nb').textContent = document.querySelectorAll('.card').length;
    addLog('['+lit+'] Bracelet connecté — MAC: '+mac,'i');
  }

  // Mise à jour des données
  document.getElementById('ac-'+sid).textContent  = acc;
  document.getElementById('gy-'+sid).textContent  = gyr;
  document.getElementById('mac-'+sid).textContent = 'MAC : '+mac;
  document.getElementById('ip-'+sid).textContent  = 'IP  : '+ip;

  const bar   = document.getElementById('bar-'+sid);
  const badge = document.getElementById('badge-'+sid);
  bar.style.width = Math.min(100,(acc/12000)*100)+'%';
  card.className = 'card '+etat.toLowerCase();

  // Bannière urgence globale
  document.getElementById('banner').style.display =
    document.querySelector('.card.urgence') ? 'block' : 'none';

  if(etat==='URGENCE'){
    badge.className='badge b-u'; badge.textContent='!! URGENCE !!';
    bar.style.background='#f44336';
    alertCounts[lit]++; totalAlertes++;
    document.getElementById('al-'+sid).textContent = alertCounts[lit];
    document.getElementById('la-'+sid).textContent = heure();
    document.getElementById('total-al').textContent = totalAlertes;
    addLog('['+lit+'] ⚠ URGENCE — acc:'+acc+' gyr:'+gyr,'u');
    beep(880,200);setTimeout(()=>beep(880,200),300);setTimeout(()=>beep(1200,500),650);
  } else if(etat==='MOUVEMENT'){
    badge.className='badge b-m'; badge.textContent='MOUVEMENT';
    bar.style.background='#ff9800';
    alertCounts[lit]++; totalAlertes++;
    document.getElementById('al-'+sid).textContent = alertCounts[lit];
    document.getElementById('la-'+sid).textContent = heure();
    document.getElementById('total-al').textContent = totalAlertes;
    addLog('['+lit+'] Mouvement détecté (acc:'+acc+')','m');
    beep(600,150);
  } else {
    badge.className='badge b-r'; badge.textContent='REPOS';
    bar.style.background='#00e676';
  }

  updateRelTable(data);
}

const ws = new WebSocket('ws://'+location.hostname+':3001');
ws.onopen=()=>{
  document.getElementById('dot').className='dot ok';
  document.getElementById('conn').textContent='Serveur connecté';
};
ws.onmessage=e=>{
  const d=JSON.parse(e.data);
  if(d.type==='init') Object.values(d.data).forEach(updateCard);
  else if(d.type==='update') updateCard(d.data);
};
ws.onclose=()=>{
  document.getElementById('dot').className='dot';
  document.getElementById('conn').textContent='Déconnecté — recharger';
  document.querySelectorAll('.status-dot').forEach(d=>d.className='status-dot');
};
</script>
</body>
</html>`;

// ── Routes ────────────────────────────────────────────
app.get('/', (req, res) => res.send(HTML));

app.post('/data', (req, res) => {
  const { lit, mac, etat, acc, gyr } = req.body;
  if (!lit) return res.sendStatus(400);

  const ip = req.ip.replace('::ffff:','');
  lits[lit] = { lit, mac: mac||'—', ip, etat, acc, gyr };

  wss.clients.forEach(c => {
    if(c.readyState===1)
      c.send(JSON.stringify({ type:'update', data: lits[lit] }));
  });

  res.sendStatus(200);
});

// ── Démarrage ─────────────────────────────────────────
const server = app.listen(3000, '0.0.0.0', () => {
  let myIP = 'localhost';
  for(const iface of Object.values(networkInterfaces())){
    for(const net of iface){
      if(net.family==='IPv4'&&!net.internal) myIP=net.address;
    }
  }
  console.log('\n╔══════════════════════════════════════════╗');
  console.log('║   SERVEUR REA DÉMARRÉ                    ║');
  console.log('╠══════════════════════════════════════════╣');
  console.log('║  Dashboard  : http://'+myIP+':3000');
  console.log('║  SERVER_IP  : '+myIP+'  ← colle dans ESP32');
  console.log('╚══════════════════════════════════════════╝\n');
});

const wss = new WebSocketServer({ port: 3001 });
wss.on('connection', ws => {
  ws.send(JSON.stringify({ type:'init', data: lits }));
});
