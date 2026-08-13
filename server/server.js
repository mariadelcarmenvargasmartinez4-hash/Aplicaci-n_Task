const http = require('http');
const db = require('./db');

const PORT = process.env.PORT || 3000;

function setCorsHeaders(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

const server = http.createServer((req, res) => {
  setCorsHeaders(res);

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const url = req.url.split('?')[0];

  // Rutas RESTful GET
  if (req.method === 'GET') {
    if (url === '/api/tasks' || url === '/tasks') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(db.getTasks()));
      return;
    }
    if (url === '/api/devices' || url === '/devices') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(db.getDevices()));
      return;
    }
    if (url === '/api/rewards' || url === '/rewards') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(db.getClaimedRewards()));
      return;
    }
    if (url === '/admin' || url === '/dashboard') {
      const fs = require('fs');
      const path = require('path');
      const htmlPath = path.join(__dirname, 'public', 'index.html');
      if (fs.existsSync(htmlPath)) {
        res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
        res.end(fs.readFileSync(htmlPath, 'utf8'));
        return;
      }
    }
    if (url === '/health' || url === '/') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ status: 'ok', server: 'HomeTask REST API', db: 'online', admin: `http://localhost:${PORT}/admin` }));
      return;
    }
  }

  // Manejador de peticiones POST (Servidor REST + compatibilidad PHP action)
  if (req.method === 'POST') {
    let bodyText = '';
    req.on('data', chunk => {
      bodyText += chunk.toString();
    });

    req.on('end', () => {
      let body = {};
      try {
        if (bodyText) body = JSON.parse(bodyText);
      } catch (e) {
        console.error('Error parseando JSON:', e);
      }

      const action = body.action || req.headers['x-action'];

      console.log(`[POST] Route: ${url} | Action: ${action}`, body);

      let responseData;

      switch (action) {
        case 'generate_pairing_code': {
          const deviceId = body.device_id || 'default_device';
          const pairing = db.generatePairingCode(deviceId);
          responseData = { success: true, pin: pairing.pin };
          break;
        }
        case 'check_pairing_status': {
          const deviceId = body.device_id || 'default_device';
          responseData = db.checkPairingStatus(deviceId);
          break;
        }
        case 'pair_device': {
          const pin = body.pin;
          const userObj = body.user || { name: body.name, username: body.username, role: body.role };
          responseData = db.pairDevice(pin, userObj);
          break;
        }
        case 'get_tasks': {
          responseData = db.getTasks();
          break;
        }
        case 'update_task_completion': {
          const id = body.id;
          const isCompleted = body.is_completed == 1 || body.is_completed === true;
          const updated = db.updateTaskCompletion(id, isCompleted);
          responseData = { success: true, task: updated };
          break;
        }
        case 'add_task': {
          const newTask = db.addTask(body);
          responseData = { success: true, task: newTask };
          break;
        }
        case 'get_devices': {
          responseData = db.getDevices();
          break;
        }
        case 'update_device_status': {
          const id = body.id;
          const isOn = body.is_on == 1 || body.is_on === true;
          const updated = db.updateDeviceStatus(id, isOn);
          responseData = { success: true, device: updated };
          break;
        }
        case 'get_claimed_rewards': {
          responseData = db.getClaimedRewards();
          break;
        }
        case 'claim_reward': {
          const claim = db.claimReward(body);
          responseData = { success: true, reward: claim };
          break;
        }
        default: {
          // Si no hay action explicita, intentar responder endpoints REST directos
          if (url.includes('/tasks')) {
            responseData = db.getTasks();
          } else if (url.includes('/devices')) {
            responseData = db.getDevices();
          } else if (url.includes('/rewards')) {
            responseData = db.getClaimedRewards();
          } else {
            responseData = { success: true, message: 'API REST operando correctamente' };
          }
        }
      }

      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(responseData));
    });
    return;
  }

  // 404 para cualquier otra ruta
  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'Ruta no encontrada' }));
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Servidor REST API escuchando en todas las interfaces (0.0.0.0:${PORT})`);
  console.log(`💻 Local Web:         http://localhost:${PORT}`);
  console.log(`📱 Emulador Android:  http://10.0.2.2:${PORT}`);
  console.log(`📶 Red Wi-Fi Móvil:   http://192.168.1.123:${PORT}`);
  console.log(`🎛️  Panel Admin:       http://localhost:${PORT}/admin`);
  console.log(`📊 Base de Datos persistente en server/database.json`);
});
