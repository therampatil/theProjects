/**
 * ShetiVaidya (शेतीवैद्य) Admin Dashboard Backend Server
 * Lightweight zero-dependency Node.js HTTP & REST API server
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const url = require('url');

const PORT = process.env.PORT || 3000;
const BASE_DIR = __dirname;
const DATA_DIR = path.join(BASE_DIR, 'data');
const EXPERTS_FILE = path.join(DATA_DIR, 'experts.json');
const CROPS_FILE = path.join(DATA_DIR, 'crops.json');

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.ico': 'image/x-icon',
};

function readJsonFile(filePath, fallback = []) {
  try {
    if (!fs.existsSync(filePath)) {
      return fallback;
    }
    const content = fs.readFileSync(filePath, 'utf-8');
    return JSON.parse(content);
  } catch (err) {
    console.error(`Failed to read ${filePath}:`, err.message);
    return fallback;
  }
}

function writeJsonFile(filePath, data) {
  try {
    fs.writeFileSync(filePath, JSON.stringify(data, null, 2), 'utf-8');
    return true;
  } catch (err) {
    console.error(`Failed to write ${filePath}:`, err.message);
    return false;
  }
}

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  });
  res.end(JSON.stringify(payload));
}

function sendText(res, statusCode, message) {
  res.writeHead(statusCode, {
    'Content-Type': 'text/plain; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
  });
  res.end(message);
}

function parseRequestBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', (chunk) => {
      body += chunk;
      if (body.length > 1e6) {
        req.destroy();
        reject(new Error('Payload too large'));
      }
    });
    req.on('end', () => {
      if (!body) {
        resolve({});
        return;
      }
      try {
        resolve(JSON.parse(body));
      } catch (err) {
        reject(new Error('Invalid JSON'));
      }
    });
    req.on('error', reject);
  });
}

function generateInitials(name) {
  if (!name) return 'तज्ज्ञ';
  const clean = name.replace(/^(तज्ज्ञ|डॉ\.|प्रा\.|श्री\.|सौ\.)\s*/, '').trim();
  const parts = clean.split(/\s+/);
  if (parts.length >= 2) {
    return (parts[0].slice(0, 2) + parts[1].slice(0, 2)).trim();
  }
  return clean.slice(0, 3);
}

const server = http.createServer(async (req, res) => {
  const parsedUrl = url.parse(req.url, true);
  const pathname = parsedUrl.pathname;
  const method = req.method;

  // Handle CORS preflight
  if (method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type',
    });
    res.end();
    return;
  }

  // --- REST API ENDPOINTS ---
  if (pathname.startsWith('/api/')) {
    // GET /api/crops
    if (pathname === '/api/crops' && method === 'GET') {
      const crops = readJsonFile(CROPS_FILE);
      sendJson(res, 200, crops);
      return;
    }

    // GET /api/stats
    if (pathname === '/api/stats' && method === 'GET') {
      const experts = readJsonFile(EXPERTS_FILE);
      const crops = readJsonFile(CROPS_FILE);
      const activeCount = experts.filter((e) => e.status === 'active').length;
      const coveredCropSet = new Set();
      experts.forEach((e) => {
        (e.supportedCropIds || []).forEach((c) => coveredCropSet.add(c));
      });
      const totalConsultations = experts.reduce(
        (sum, e) => sum + (e.consultationsCount || 0),
        0
      );
      const avgRating = experts.length
        ? (
            experts.reduce((sum, e) => sum + (e.rating || 4.8), 0) /
            experts.length
          ).toFixed(1)
        : '5.0';

      sendJson(res, 200, {
        totalExperts: experts.length,
        activeExperts: activeCount,
        totalCrops: crops.length,
        coveredCropsCount: coveredCropSet.size,
        coveragePercentage: crops.length
          ? Math.round((coveredCropSet.size / crops.length) * 100)
          : 0,
        totalConsultations,
        avgRating,
      });
      return;
    }

    // GET /api/experts
    if (pathname === '/api/experts' && method === 'GET') {
      const experts = readJsonFile(EXPERTS_FILE);
      sendJson(res, 200, experts);
      return;
    }

    // POST /api/experts (Create expert)
    if (pathname === '/api/experts' && method === 'POST') {
      try {
        const body = await parseRequestBody(req);
        if (!body.nameMarathi || !body.qualificationMarathi) {
          sendJson(res, 400, {
            error: 'nameMarathi and qualificationMarathi are required.',
          });
          return;
        }

        const experts = readJsonFile(EXPERTS_FILE);
        const newExpert = {
          id: `exp_${Date.now()}`,
          nameMarathi: body.nameMarathi.trim(),
          nameEnglish: body.nameEnglish ? body.nameEnglish.trim() : '',
          qualificationMarathi: body.qualificationMarathi.trim(),
          specialtyMarathi: body.specialtyMarathi
            ? body.specialtyMarathi.trim()
            : 'कृषी सल्लागार',
          experienceYears: Number(body.experienceYears) || 1,
          rating: Number(body.rating) || 5.0,
          initials: body.initials || generateInitials(body.nameMarathi),
          supportedCropIds: Array.isArray(body.supportedCropIds)
            ? body.supportedCropIds
            : [],
          phone: body.phone ? body.phone.trim() : '',
          email: body.email ? body.email.trim() : '',
          location: body.location ? body.location.trim() : 'महाराष्ट्र',
          status: body.status || 'active',
          consultationsCount: Number(body.consultationsCount) || 0,
          registeredDate:
            body.registeredDate || new Date().toISOString().split('T')[0],
          bioMarathi: body.bioMarathi ? body.bioMarathi.trim() : '',
        };

        experts.unshift(newExpert);
        writeJsonFile(EXPERTS_FILE, experts);
        sendJson(res, 201, newExpert);
      } catch (err) {
        sendJson(res, 500, { error: err.message });
      }
      return;
    }

    // PUT /api/experts/:id (Update expert)
    if (pathname.startsWith('/api/experts/') && method === 'PUT') {
      const id = decodeURIComponent(pathname.replace('/api/experts/', ''));
      try {
        const body = await parseRequestBody(req);
        const experts = readJsonFile(EXPERTS_FILE);
        const index = experts.findIndex((e) => e.id === id);
        if (index === -1) {
          sendJson(res, 404, { error: 'Expert not found' });
          return;
        }

        experts[index] = {
          ...experts[index],
          ...body,
          id, // ensure ID is preserved
          nameMarathi: body.nameMarathi ? body.nameMarathi.trim() : experts[index].nameMarathi,
          qualificationMarathi: body.qualificationMarathi
            ? body.qualificationMarathi.trim()
            : experts[index].qualificationMarathi,
          specialtyMarathi: body.specialtyMarathi
            ? body.specialtyMarathi.trim()
            : experts[index].specialtyMarathi,
          experienceYears:
            body.experienceYears !== undefined
              ? Number(body.experienceYears)
              : experts[index].experienceYears,
          supportedCropIds: Array.isArray(body.supportedCropIds)
            ? body.supportedCropIds
            : experts[index].supportedCropIds,
        };

        writeJsonFile(EXPERTS_FILE, experts);
        sendJson(res, 200, experts[index]);
      } catch (err) {
        sendJson(res, 500, { error: err.message });
      }
      return;
    }

    // DELETE /api/experts/:id (Delete expert)
    if (pathname.startsWith('/api/experts/') && method === 'DELETE') {
      const id = decodeURIComponent(pathname.replace('/api/experts/', ''));
      const experts = readJsonFile(EXPERTS_FILE);
      const filtered = experts.filter((e) => e.id !== id);
      if (filtered.length === experts.length) {
        sendJson(res, 404, { error: 'Expert not found' });
        return;
      }
      writeJsonFile(EXPERTS_FILE, filtered);
      sendJson(res, 200, { success: true, id });
      return;
    }

    sendJson(res, 404, { error: 'API endpoint not found' });
    return;
  }

  // --- STATIC FILE SERVING ---
  let safePath = path.normalize(pathname).replace(/^(\.\.[/\\])+/, '');
  if (safePath === '/' || safePath === '\\') {
    safePath = '/index.html';
  }

  const filePath = path.join(BASE_DIR, safePath);
  const ext = path.extname(filePath).toLowerCase();

  fs.stat(filePath, (err, stats) => {
    if (err || !stats.isFile()) {
      // Fallback to index.html for single-page app routes
      const indexPath = path.join(BASE_DIR, 'index.html');
      fs.readFile(indexPath, (indexErr, indexData) => {
        if (indexErr) {
          sendText(res, 404, '404 Not Found');
          return;
        }
        res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
        res.end(indexData);
      });
      return;
    }

    const contentType = MIME_TYPES[ext] || 'application/octet-stream';
    res.writeHead(200, { 'Content-Type': contentType });
    fs.createReadStream(filePath).pipe(res);
  });
});

server.listen(PORT, () => {
  console.log(`\n======================================================`);
  console.log(`🌾 ShetiVaidya (शेतीवैद्य) Admin Dashboard Web Server`);
  console.log(`🚀 Live at: http://localhost:${PORT}`);
  console.log(`📁 Workspace: ${BASE_DIR}`);
  console.log(`======================================================\n`);
});

