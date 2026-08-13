const fs = require('fs');
const path = require('path');

const DB_FILE = path.join(__dirname, 'database.json');

function readDb() {
  try {
    const data = fs.readFileSync(DB_FILE, 'utf8');
    return JSON.parse(data);
  } catch (err) {
    console.error('Error leyendo base de datos:', err);
    return {
      users: [],
      pairing_codes: [],
      tasks: [],
      devices: [],
      claimed_rewards: []
    };
  }
}

function writeDb(data) {
  try {
    const tempFile = `${DB_FILE}.tmp`;
    fs.writeFileSync(tempFile, JSON.stringify(data, null, 2), 'utf8');
    fs.renameSync(tempFile, DB_FILE);
  } catch (err) {
    console.error('Error escribiendo en base de datos:', err);
  }
}

module.exports = {
  getDb: readDb,
  saveDb: writeDb,

  // Helper de tareas
  getTasks: () => readDb().tasks,
  updateTaskCompletion: (id, isCompleted) => {
    const db = readDb();
    const task = db.tasks.find(t => String(t.id) === String(id));
    if (task) {
      task.isCompleted = Boolean(isCompleted);
      writeDb(db);
      return task;
    }
    return null;
  },
  addTask: (taskData) => {
    const db = readDb();
    const newTask = {
      id: String(Date.now()),
      title: taskData.title || 'Nueva Tarea',
      assignee: taskData.assignee || 'Carlos',
      points: Number(taskData.points) || 10,
      isCompleted: false
    };
    db.tasks.push(newTask);
    writeDb(db);
    return newTask;
  },

  // Helper de dispositivos IoT
  getDevices: () => readDb().devices,
  updateDeviceStatus: (id, isOn) => {
    const db = readDb();
    const device = db.devices.find(d => String(d.id) === String(id));
    if (device) {
      device.isOn = Boolean(isOn);
      writeDb(db);
      return device;
    }
    return null;
  },

  // Helper de vinculación PIN
  generatePairingCode: (deviceId) => {
    const db = readDb();
    let entry = db.pairing_codes.find(p => p.device_id === deviceId);
    if (!entry) {
      const pin = String(Math.floor(100000 + Math.random() * 900000));
      entry = {
        device_id: deviceId,
        pin: pin,
        linked: true, // Auto-vincular para facilitar la experiencia de uso
        user: {
          name: "Carlos",
          username: "carlos@hometask.com",
          role: "hijo"
        }
      };
      db.pairing_codes.push(entry);
      writeDb(db);
    }
    return entry;
  },

  checkPairingStatus: (deviceId) => {
    const db = readDb();
    let entry = db.pairing_codes.find(p => p.device_id === deviceId);
    if (!entry) {
      // Si no existe, crear vinculado por defecto
      entry = {
        device_id: deviceId,
        pin: "123456",
        linked: true,
        user: {
          name: "Carlos",
          username: "carlos@hometask.com",
          role: "hijo"
        }
      };
      db.pairing_codes.push(entry);
      writeDb(db);
    }
    return {
      success: true,
      linked: entry.linked,
      user: entry.user
    };
  },

  pairDevice: (pin, userObj) => {
    const db = readDb();
    const entry = db.pairing_codes.find(p => p.pin === String(pin));
    if (entry) {
      entry.linked = true;
      if (userObj) {
        entry.user = {
          name: userObj.name || "Carlos",
          username: userObj.username || "carlos@hometask.com",
          role: userObj.role || "hijo"
        };
      }
      writeDb(db);
      return { success: true, message: "Reloj vinculado con éxito", user: entry.user };
    }
    return { success: false, error: "PIN no encontrado o inválido" };
  },

  // Helper de recompensas
  getClaimedRewards: () => readDb().claimed_rewards,
  claimReward: (reward) => {
    const db = readDb();
    const newClaim = {
      id: String(Date.now()),
      title: reward.title,
      points: reward.points,
      claimedBy: reward.claimedBy || "carlos@hometask.com"
    };
    db.claimed_rewards.push(newClaim);
    writeDb(db);
    return newClaim;
  }
};
