/**
 * DÉMARREUR PRINCIPAL — REA System
 * Lance backend + frontend automatiquement
 */
const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');

const ROOT = __dirname;

console.log('\n╔══════════════════════════════════════════════════════╗');
console.log('║    SYSTÈME INTELLIGENT DE RÉANIMATION — REA          ║');
console.log('╚══════════════════════════════════════════════════════╝\n');

function run(cmd, args, cwd, label, color) {
  const colors = { green: '\x1b[32m', blue: '\x1b[34m', yellow: '\x1b[33m', reset: '\x1b[0m' };
  const c = colors[color] || colors.reset;

  const proc = spawn(cmd, args, {
    cwd,
    shell: true,
    stdio: ['ignore', 'pipe', 'pipe']
  });

  proc.stdout.on('data', d => {
    d.toString().split('\n').filter(l => l.trim()).forEach(line => {
      console.log(`${c}[${label}]${colors.reset} ${line}`);
    });
  });

  proc.stderr.on('data', d => {
    d.toString().split('\n').filter(l => l.trim()).forEach(line => {
      if (!line.includes('DeprecationWarning') && !line.includes('ExperimentalWarning')) {
        console.log(`${c}[${label}]${colors.reset} ${line}`);
      }
    });
  });

  proc.on('close', code => {
    if (code !== 0) console.log(`\x1b[31m[${label}] Arrêté (code ${code})\x1b[0m`);
  });

  return proc;
}

// Installer les dépendances si nécessaire
async function installIfNeeded(dir, label) {
  if (!fs.existsSync(path.join(dir, 'node_modules'))) {
    console.log(`\x1b[33m[INSTALL]\x1b[0m Installation ${label}...`);
    await new Promise((resolve, reject) => {
      const p = spawn('npm', ['install'], { cwd: dir, shell: true, stdio: 'inherit' });
      p.on('close', code => code === 0 ? resolve() : reject(new Error(`npm install failed in ${label}`)));
    });
    console.log(`\x1b[32m[INSTALL]\x1b[0m ${label} prêt ✅`);
  }
}

async function main() {
  const backendDir  = path.join(ROOT, 'backend');
  const frontendDir = path.join(ROOT, 'frontend');

  // Installer dépendances
  await installIfNeeded(backendDir, 'Backend');
  await installIfNeeded(frontendDir, 'Frontend');

  // Copier .env si absent
  const envFile = path.join(backendDir, '.env');
  const envExample = path.join(backendDir, '.env.example');
  if (!fs.existsSync(envFile) && fs.existsSync(envExample)) {
    fs.copyFileSync(envExample, envFile);
    console.log('\x1b[32m[CONFIG]\x1b[0m .env créé ✅');
  }

  console.log('\n\x1b[36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\x1b[0m');
  console.log('\x1b[36m  Démarrage des services...\x1b[0m');
  console.log('\x1b[36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\x1b[0m\n');

  // Démarrer backend
  run('node', ['src/server.js'], backendDir, 'BACKEND', 'green');

  // Attendre 4 secondes puis démarrer frontend
  await new Promise(r => setTimeout(r, 4000));
  run('npm', ['start'], frontendDir, 'FRONTEND', 'blue');

  console.log('\n\x1b[36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\x1b[0m');
  console.log('\x1b[32m  ✅ Système REA en cours de démarrage...\x1b[0m');
  console.log('\x1b[36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\x1b[0m');
  console.log('\n  🌐 Dashboard Web : \x1b[4mhttp://localhost:3000\x1b[0m');
  console.log('  🔧 API Backend   : \x1b[4mhttp://localhost:5001/api\x1b[0m');
  console.log('\n  Comptes:');
  console.log('  👨‍⚕️  Médecin   : benali@rea.dz    /  Doctor@1234');
  console.log('  👩‍⚕️  Infirmier : hadj@rea.dz      /  Nurse@1234\n');

  // Ouvrir le navigateur après 15 secondes
  setTimeout(() => {
    const { exec } = require('child_process');
    exec('start http://localhost:3000');
  }, 15000);
}

main().catch(console.error);
