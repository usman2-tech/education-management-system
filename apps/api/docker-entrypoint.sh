#!/bin/sh
set -e

echo "================================================================="
echo "   EMS NestJS API Container Initializing                         "
echo "================================================================="

# Automatic database migration deployment
if [ "$SKIP_MIGRATIONS" != "true" ]; then
  echo "[1/2] Deploying Prisma migrations..."
  npx prisma migrate deploy --schema=apps/api/prisma/schema.prisma || {
    echo "Warning: Migration failed, waiting 3s before retrying..."
    sleep 3
    npx prisma migrate deploy --schema=apps/api/prisma/schema.prisma
  }
  echo "✔ Database migrations applied successfully."
fi

# Optional demonstration fixtures seeding
if [ "$ALLOW_DEMO_SEED" = "true" ] || [ "$SEED_DEMO_DATA" = "true" ]; then
  echo "[2/2] Seeding demonstration fixtures (ALLOW_DEMO_SEED=true)..."
  if [ -f "apps/api/dist/apps/api/prisma/seed.js" ]; then
    node apps/api/dist/apps/api/prisma/seed.js || echo "Notice: Seed finished (fixtures may already exist)."
  elif [ -f "apps/api/prisma/seed.ts" ]; then
    npx ts-node apps/api/prisma/seed.ts || echo "Notice: Seed finished."
  fi
  echo "✔ Seed check complete."
else
  echo "[2/2] Skipping demo seeding (ALLOW_DEMO_SEED != true)."
fi

echo "================================================================="
echo "   Starting NestJS Application Server                            "
echo "================================================================="

exec "$@"
