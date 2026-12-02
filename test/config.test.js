const { test } = require('node:test');
const assert = require('node:assert/strict');
const { loadConfig } = require('../src/config');

const STORAGE_ENV = [
  'NODE_ENV',
  'STORAGE_PROVIDER',
  'PUBLIC_BASE_URL',
  'CLOUDINARY_CLOUD_NAME',
  'CLOUDINARY_API_KEY',
  'CLOUDINARY_API_SECRET',
];

function withEnvironment(values, callback) {
  const original = Object.fromEntries(
    STORAGE_ENV.map((key) => [key, process.env[key]]),
  );
  try {
    for (const key of STORAGE_ENV) delete process.env[key];
    Object.assign(process.env, values);
    return callback();
  } finally {
    for (const key of STORAGE_ENV) {
      if (original[key] === undefined) delete process.env[key];
      else process.env[key] = original[key];
    }
  }
}

test('explicit Cloudinary selection fails clearly when credentials are missing', () => {
  withEnvironment(
    { NODE_ENV: 'test', STORAGE_PROVIDER: 'cloudinary' },
    () => {
      assert.throws(
        () => loadConfig(),
        /CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET/,
      );
    },
  );
});

test('Cloudinary is selected by default when all credentials are present', () => {
  withEnvironment(
    {
      NODE_ENV: 'test',
      CLOUDINARY_CLOUD_NAME: 'test-cloud',
      CLOUDINARY_API_KEY: 'test-key',
      CLOUDINARY_API_SECRET: 'test-secret',
    },
    () => {
      assert.equal(
        loadConfig({ jwtSecret: 'test-secret' }).storageProvider,
        'cloudinary',
      );
    },
  );
});

test('production local storage rejects localhost public URLs', () => {
  withEnvironment(
    { NODE_ENV: 'production', STORAGE_PROVIDER: 'local' },
    () => {
      assert.throws(
        () => loadConfig({ jwtSecret: 'test-secret' }),
        /PUBLIC_BASE_URL must be configured to a public URL/,
      );
    },
  );
});
