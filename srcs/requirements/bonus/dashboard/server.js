const express = require('express');
const net = require('net');
const path = require('path');

const app = express();
const PORT = process.env.DASHBOARD_INTERNAL_PORT || 5000;

const SERVICES = [
    { name: 'NGINX', host: 'nginx', port: parseInt(process.env.NGINX_INTERNAL_PORT) },
    { name: 'WordPress', host: 'wordpress', port: parseInt(process.env.WORDPRESS_INTERNAL_PORT) },
    { name: 'MariaDB', host: 'mariadb', port: parseInt(process.env.MARIADB_INTERNAL_PORT) },
    { name: 'Adminer', host: 'adminer', port: parseInt(process.env.ADMINER_INTERNAL_PORT) },
    { name: 'Static', host: 'static', port: parseInt(process.env.STATIC_INTERNAL_PORT) },
    { name: 'Redis', host: 'redis', port: parseInt(process.env.REDIS_INTERNAL_PORT) },
    { name: 'FTP', host: 'ftp', port: parseInt(process.env.FTP_INTERNAL_PORT) },
];

app.use(express.json());

app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

function checkPort(host, port, timeout = 2000) {
    return new Promise((resolve) => {
        const socket = new net.Socket();
        
        socket.setTimeout(timeout);
        
        socket.on('connect', () => {
            socket.destroy();
            resolve(true);
        });
        
        socket.on('timeout', () => {
            socket.destroy();
            resolve(false);
        });
        
        socket.on('error', () => {
            socket.destroy();
            resolve(false);
        });
        
        socket.connect(port, host);
    });
}

app.get('/api/status', async (req, res) => {
    const results = await Promise.all(SERVICES.map(async (service) => {
        const isOnline = await checkPort(service.host, service.port);
        return {
            name: service.name,
            host: service.host,
            port: service.port,
            status: isOnline ? 'online' : 'offline'
        };
    }));
    
    res.json({ services: results });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Dashboard running on port ${PORT}`);
});
