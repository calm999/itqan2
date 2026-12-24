// Centralized project environment configuration.
// Keeps Itqan 2 (active development) 100% isolated from Itqan 1 (production) even on the same GitHub Pages origin.

export const APP_CONFIG = Object.freeze({
  projectId: 'itqan2',
  isDevEdition: true,
  brandAr: 'إتقان 2',
  brandEn: 'Itqan 2',
  storageKey: 'itqan2_halaqah_state_v1',
  dbName: 'itqan2_halaqah_db',
  authKey: 'itqan2_auth_session_v1',
  langKey: 'itqan2_lang',
  themeKey: 'itqan2_theme',
  cloudConfigKey: 'itqan2_cloud_sync_cfg_v1',
  githubConfigKey: 'itqan2_github_db_config_v1',
  defaultRoomId: 'itqan2_main',
  repoOwner: 'calm999',
  repoName: 'itqan2',
  liveUrl: 'https://calm999.github.io/itqan2/',
  productionRepoOwner: 'calm999',
  productionRepoName: 'itqan-halaqah',
  productionLiveUrl: 'https://calm999.github.io/itqan-halaqah/',
});
