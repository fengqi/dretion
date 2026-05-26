/** @type {import('@docusaurus/plugin-content-docs').SidebarsConfig} */
const sidebars = {
  docsSidebar: [
    'intro',
    'installation',
    'configuration',
    'usage',
    {
      type: 'category',
      label: '开发',
      items: ['api', 'development'],
    },
    'deployment',
  ],
};

export default sidebars;
