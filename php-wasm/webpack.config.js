const path = require('path');
module.exports = {
	entry: './src/index.js',
	output: {
		filename: 'main.js',
		path: path.resolve(__dirname, 'dist')
	},
	devServer: {
		port: 8080,
		proxy: [
			{
				context: ['/api'],
				target: 'http://localhost:18080',
				changeOrigin: true
			}
		]
	}
};
