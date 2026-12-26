module.exports = function (api) {
  api.cache(true);
  return {
    presets: ['babel-preset-expo'],
    plugins: [
      'react-native-reanimated/plugin',
      [
        'module-resolver',
        {
          root: ['./src'],
          alias: {
            '@': './src',
            '@components': './src/components',
            '@features': './src/features',
            '@store': './src/store',
            '@services': './src/services',
            '@hooks': './src/hooks',
            '@config': './src/config',
            '@utils': './src/utils',
            '@navigation': './src/navigation',
            '@assets': './src/assets',
          },
        },
      ],
    ],
  };
};
