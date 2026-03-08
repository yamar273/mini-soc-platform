<?php

$config = array(
  'MISP' => array(
    'baseurl' => getenv('MISP_BASE_URL') ?: 'http://localhost:8080',
    'org' => 'MiniSOC',
    'live' => 1,
    'background_jobs' => 1,
    'encryption_key' => 'CHANGE_ME_ENCRYPTION_KEY',
    'uuid' => '11111111-2222-3333-4444-555555555555',
    'host_org_id' => 1,
    'email' => 'soc@example.local',
    'contact' => 'SOC Team',
    'language' => 'eng'
  ),
  'Security' => array(
    'salt' => 'CHANGE_ME_LONG_RANDOM_SALT',
    'cipherSeed' => 'CHANGE_ME_LONG_RANDOM_CIPHER_SEED'
  ),
  'GnuPG' => array(
    'email' => 'soc@example.local',
    'password' => '',
    'homedir' => '/var/www/MISP/.gnupg',
    'binary' => '/usr/bin/gpg'
  ),
  'Plugin' => array(
    'Cortex_services_enable' => true,
    'Cortex_services_url' => 'http://cortex:9001',
    'Cortex_services_api_key' => 'CHANGE_CORTEX_API_KEY',
    'Cortex_services_timeout' => 120
  ),
  'SimpleBackgroundJobs' => array(
    'enabled' => true,
    'redis_host' => 'misp-redis',
    'redis_port' => 6379,
    'redis_database' => 13
  )
);
