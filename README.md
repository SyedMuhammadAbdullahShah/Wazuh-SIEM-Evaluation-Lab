# Wazuh SIEM & XDR: Architecture, Practical Evaluation & Research Review

A practical deployment, attack simulation, and comparative evaluation of **Wazuh v4.14.10** conducted in an isolated three-VM VMware lab environment. This project evaluates host-based intrusion detection (HIDS), real-time File Integrity Monitoring (FIM), automated Active Response mitigation, and architectural blind spots against industry literature.

---

## Lab Architecture & Environment

The testbed was deployed on a private VMware NAT subnet (`192.168.218.0/24`) using synthetic accounts and isolated test data:

| Node | Role | OS | Specs | IP Address |
| :--- | :--- | :--- | :--- | :--- |
| **VM1 (`wazuh-server`)** | Wazuh Manager, Indexer (OpenSearch), Dashboard | Ubuntu 22.04.5 LTS Server | 4 vCPU, 8 GB RAM, 50 GB Disk | `192.168.218.131` |
| **VM2 (`wazuh-agent`)** | Monitored Endpoint (Apache2, SSH, FIM, Active Response) | Ubuntu 22.04.5 LTS | 2 vCPU, 2 GB RAM, 25 GB Disk | `192.168.218.132` |
| **VM3 (`kali`)** | Attacker Machine (Hydra, Nmap, cURL) | Kali Linux | 4 vCPU, 4 GB RAM, 80 GB Disk | `192.168.218.129` |

---

## Key Demonstrations & Findings

### Strengths Validated
1. **SSH Brute-Force Detection & Active Response:** Simulated credential stuffing via Hydra (`rule 5760`), mapped to MITRE ATT&CK `T1110.001` & `T1021.004`. Configured `firewall-drop` (`rule 651`) to automatically block the attacker IP within seconds and lift the ban after a 180-second timeout (`rule 652`).
2. **Real-Time File Integrity Monitoring (FIM):** Configured `<syscheck>` with `realtime="yes"` and `report_changes="yes"` to capture file creation (`rule 554`), tampering with line-by-line content diffs and MD5/SHA1/SHA256 hashes (`rule 550`), and deletion (`rule 553`).
3. **Web Attack Detection & Automated Containment:** Monitored Apache2 access logs for SQL Injection, XSS, and Directory Traversal payloads (`rule 31106`, MITRE `T1190`), triggering automated firewall containment.

### Architectural Weaknesses Identified
1. **Agent Downtime Blind Spot:** Stopping the `wazuh-agent` service suppresses host telemetry; local authentication failures during downtime are never forwarded retroactively once the agent restarts.
2. **Lack of Native Network Intrusion Detection (NIDS):** TCP SYN port scans (`nmap -sS`) captured on the wire via `tcpdump` generated zero Wazuh alerts without an external network sensor like Suricata or Zeek.
3. **Custom Log Onboarding Overhead:** Ingesting nested JSON application logs without custom decoders/rules in `local_rules.xml` produces no dashboard visibility when raw event archiving (`logall_json`) is disabled.

---
## Team & Contributions
This project was completed collaboratively:

Syed Muhammad Abdullah Shah — Wazuh server/agent deployment, lab architecture setup, and functional attack/response simulations (SSH brute force, FIM, Web attacks).

Abuzar — Architectural weakness testing, packet capture analysis, and empirical evidence collection.

Abdullah Imran Bajwa — Systematic literature search, 10-paper comparative synthesis, and in-depth analysis of telemetry pipeline overload research.

---
## Repository Structure
├── rules/
│   └── local_rules.xml              # Custom Wazuh rules to fix nested JSON detection gap

├── scripts/
│   └── simulate_attacks.sh          # Automated Kali script for Web, Nmap, and SSH tests

```text
├── Technical_Report_CYA1.pdf        # Full technical report, lab methodology, evaluation & literature summary
├── Wazuh_Evidence_File.pdf          # Complete chronological log & dashboard screenshot companion (E1–E62)
├── Literature_Table_Ten_Papers.pdf  # Comparative review table of 10 peer-reviewed Wazuh research papers
└── artifacts/                       # Raw exported configurations, logs, alerts, and packet captures
    ├── manager_ossec.conf           # Manager configuration with Active Response rules (sanitized)
    ├── agent_ossec.conf             # Agent configuration for FIM, Apache, and JSON log collection
    ├── active-responses.log         # Firewall-drop add/delete execution logs
    ├── alerts_rule5760.json         # SSH authentication failure alerts
    ├── alerts_rule651.json          # Active response host-block alerts
    ├── alerts_rule652.json          # Active response host-unblock alerts
    ├── alerts_fim.json              # Real-time syscheck alerts with content diffs
    ├── alerts_rule31106.json        # Web attack detection alerts (SQLi, XSS, Path Traversal)
    ├── apache_access_excerpt.txt    # Raw Apache2 access log entries from web attack tests
    ├── auth_log_excerpt.txt         # Local auth.log records during agent downtime test
    ├── app_event.json               # Custom nested JSON payload used for rule-gap testing
    └── nmap_capture.pcap            # Wireshark/tcpdump packet capture of undetected SYN scan
