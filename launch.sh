#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Quantum Research Tool ==="
echo "Path: $SCRIPT_DIR"
echo ""

echo "[1/3] Installing dependencies..."
pip install -r requirements.txt --quiet

echo ""
echo "[2/3] Verifying IBM Quantum connection..."
python -c "
import yaml
from pathlib import Path

cfg = yaml.safe_load(Path('config/ibm_config.yaml').read_text())
key = cfg['ibm_quantum'].get('api_key', '').strip()

if key:
    try:
        from qiskit_ibm_runtime import QiskitRuntimeService
        svc = QiskitRuntimeService(channel='ibm_quantum', token=key)
        backends = svc.backends()
        print(f'[+] IBM Quantum connected. Backends: {[b.name for b in backends[:8]]}')
        preferred = cfg['ibm_quantum']['preferred_backend']
        try:
            b = svc.backend(preferred)
            status = b.status()
            print(f'    {preferred}: {status.status_msg} | Queue: {status.pending_jobs}')
        except Exception as e:
            print(f'    {preferred}: unavailable ({e})')
    except Exception as e:
        print(f'[-] IBM connection failed: {e}')
        print('    Runs will use AerSimulator (labelled SIMULATED)')
else:
    print('[!] No IBM API key in config/ibm_config.yaml')
    print('    Get free access at: https://quantum.ibm.com')
    print('    All runs will use AerSimulator (labelled SIMULATED)')
"

mkdir -p results

echo ""
echo "[3/3] Launching JupyterLab on http://localhost:8888"
echo "      Run notebooks in order: 01 -> 02 -> 03 -> 04"
echo "      Press Ctrl+C to stop."
echo ""

jupyter lab \
    --notebook-dir=notebooks/ \
    --no-browser \
    --port=8888 \
    --ServerApp.token='' \
    --ServerApp.password='' \
    --ServerApp.allow_origin='*'
