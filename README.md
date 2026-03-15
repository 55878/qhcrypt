# Quantum Cryptography Research Tool

Real Qiskit circuits + Jupyter notebooks for quantum threat analysis and PQC migration research.

## Quick Start

```bash
cd E:/projects/quantum_research
bash launch.sh
# Open http://localhost:8888
```

## IBM Quantum Setup (Free Tier)

1. Create account at [quantum.ibm.com](https://quantum.ibm.com)
2. Go to **Account** → **API Token** → Copy token
3. Paste into `config/ibm_config.yaml`:
   ```yaml
   ibm_quantum:
     api_key: "YOUR_TOKEN_HERE"
   ```

Without a key, all runs fall back to **AerSimulator** and are labelled `simulated: true`.

## Notebook Workflow

| # | Notebook | Purpose |
|---|---|---|
| 01 | `01_shors_live.ipynb` | Shor's on IBM hardware or AerSimulator |
| 02 | `02_attack_surface.ipynb` | TLS cert extraction + qubit requirements |
| 03 | `03_pqc_gap_analysis.ipynb` | PQC benchmarks + migration cost |
| 04 | `04_report_generator.ipynb` | CVE-style report, CVSS v3.1, PDF |

Run in order: 01 → 02 → 03 → 04.

## Adding Authorized Targets

Edit `config/targets.yaml`. **Only add hosts you own or have written authorization to test.**

```yaml
targets:
  - host: "your-server.example.com"
    port: 443
    label: "my-server"
    authorized: true
```

## liboqs (PQC benchmarks)

Notebook 03 requires the liboqs native library:

```bash
# Ubuntu/Debian / WSL
sudo apt install cmake ninja-build libssl-dev
git clone --depth 1 https://github.com/open-quantum-safe/liboqs
cd liboqs && cmake -S . -B build && cmake --build build && sudo cmake --install build
pip install liboqs-python

# macOS
brew install liboqs && pip install liboqs-python
```

## Results

All outputs in `results/`:
- `shor_runs.jsonl` — Shor's runs with backend + shot count
- `cipher_findings.jsonl` — TLS analysis
- `pqc_benchmarks.jsonl` — PQC timing
- `report_YYYYMMDD_HHMMSS.{md,json,pdf}` — generated reports
- `*.png` — charts

## Security

- `config/ibm_config.yaml` and `config/targets.yaml` are in `.gitignore`
- Only `authorized: true` hosts in targets.yaml are contacted
- No results leave `E:/projects/quantum_research/` without explicit export

## Backends

| Backend | Qubits | Notes |
|---|---|---|
| `ibm_brisbane` | 127 | Eagle r3, preferred |
| `ibm_nairobi` | 7 | Falcon, fallback |
| `AerSimulator` | unlimited | Automatic fallback, labelled SIMULATED |
