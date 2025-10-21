/**
 * PM2 Ecosystem Configuration
 *
 * Usage:
 * - Start: pm2 start ecosystem.config.js
 * - Stop: pm2 stop ecosystem.config.js
 * - Restart: pm2 restart ecosystem.config.js
 * - Delete: pm2 delete ecosystem.config.js
 */

module.exports = {
  apps: [
    {
      name: 'test-app-api',
      script: './server/server.js',
      cwd: '/var/www/test-app',
      instances: 1,
      autorestart: true,
      watch: false,
      max_memory_restart: '1G',
      env: {
        NODE_ENV: 'production',
        PORT: 3000
      },
      error_file: '/var/www/test-app/logs/api-error.log',
      out_file: '/var/www/test-app/logs/api-out.log',
      log_file: '/var/www/test-app/logs/api-combined.log',
      time: true,
      merge_logs: true,
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z'
    }
  ],

  deploy: {
    production: {
      user: 'your-user',
      host: 'your-vps-ip',
      ref: 'origin/main',
      repo: 'https://github.com/your-username/test-app.git',
      path: '/var/www/test-app',
      'pre-deploy-local': '',
      'post-deploy': 'cd server && npm install --production && cd .. && npm install && npm run build -- --configuration production && pm2 reload ecosystem.config.js --env production',
      'pre-setup': ''
    }
  }
};
