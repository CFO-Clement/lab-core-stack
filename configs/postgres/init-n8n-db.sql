-- Create additional databases and users for services
DO $$
BEGIN
   -- Create n8n database and user
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'n8n') THEN
      CREATE DATABASE n8n;
   END IF;

   IF NOT EXISTS (SELECT FROM pg_user WHERE usename = 'n8n') THEN
      CREATE USER n8n;
   END IF;


   -- Create woodpecker database and user
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'woodpecker') THEN
      CREATE DATABASE woodpecker;
   END IF;

   IF NOT EXISTS (SELECT FROM pg_user WHERE usename = 'woodpecker') THEN
      CREATE USER woodpecker;
   END IF;
END
$$;
