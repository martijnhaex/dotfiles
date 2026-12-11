#!/bin/sh
set -eu

echo "🐳 Starting Colima..."
colima start --cpu 4 --memory 8 --disk 100 --runtime docker --vm-type vz --vz-rosetta
echo "✅ Colima is running."
