const fs = require('fs');
const path = require('path');
const multer = require('multer');

const uploadsRoot = path.join(__dirname, '..', 'uploads');

const ensureDir = (dirPath) => {
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
};

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    let subFolder = 'misc';
    if (file.fieldname === 'photos') subFolder = 'complaints';
    else if (file.fieldname === 'audio') subFolder = 'voice';
    else if (file.fieldname === 'media') subFolder = 'toofan';
    else if (file.fieldname === 'documents') subFolder = 'documents';

    const targetDir = path.join(uploadsRoot, subFolder);
    ensureDir(targetDir);
    cb(null, targetDir);
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    const safeName = path
      .basename(file.originalname, ext)
      .replace(/[^a-zA-Z0-9_-]/g, '_')
      .slice(0, 40);
    cb(null, `${Date.now()}-${safeName}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: {
    fileSize: 15 * 1024 * 1024, // 15 MB per file
  },
});

module.exports = {
  upload,
  uploadsRoot,
};
