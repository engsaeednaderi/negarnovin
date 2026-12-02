# A Reproducible VPS Evaluation Lab

**A practical, vendor-neutral learning module for measuring CPU scheduling, storage I/O, and network behaviour inside Linux virtual machines**

- Author: Saeed Naderi
- Professional affiliation: Technical Operations, [NegarNovin](https://negarnovin.com/) (disclosed for transparency)
- Level: Intermediate
- Duration: 90–150 minutes
- Format: Hands-on Linux lab, instructor-led or self-guided
- Educational content: [CC BY 4.0](LICENSE-CONTENT.md)
- Scripts and code: [MIT](LICENSE)

This repository contains the editable source of a practical learning module. Learners document test conditions, collect guest-visible evidence, repeat measurements, and distinguish measurements from interpretations. The module does not rank providers, certify infrastructure, publish provider performance claims, or promote a commercial product.

The module is intended for learners with shell access to a Linux virtual machine and permission to run bounded diagnostic workloads. It can support undergraduate systems-administration or cloud-computing teaching, IT workforce training, or independent professional development.

## Start here

1. Read [lesson-plan.md](lesson-plan.md), especially the authorisation and operational-safety requirements.
2. Review [REPORT-TEMPLATE.csv](REPORT-TEMPLATE.csv).
3. Make the scripts executable:  
       chmod +x scripts/*.sh
4. Run the baseline collector and selected exercises.
5. Do not run network tests until the remote endpoint operator has authorised them.

The original public reading copy and downloadable formats are also available at [Infrastructure Field Notes](https://infrastructurefieldnotes.wordpress.com/2026/12/02/reproducible-vps-evaluation-lab-cpu-storage-network/). The files in this repository are the editable source for this journal submission.

## Learning objectives

After completing the module, learners should be able to:

1. Record the guest configuration and tool versions needed to reproduce a VPS test.
2. Measure single-thread and multi-thread CPU throughput with sysbench while observing guest-visible CPU steal time.
3. Run controlled storage workloads with fio against a temporary file rather than a raw device or production volume.
4. Measure network throughput in both directions and collect latency and route observations using authorised endpoints.
5. Summarise repeated trials using a median and range, and label conclusions as measurements, interpretations, or hypotheses.
6. Explain what guest-level tests cannot reveal about a hypervisor, shared storage pool, or upstream network.

## Module structure

See [lesson-plan.md](lesson-plan.md) for timings, instructions, command sequences, expected evidence, discussion prompts, and assessment.

| Activity | Suggested time | Main tools |
|---|---:|---|
| Prepare and record the baseline | 15–20 min | Linux shell, lscpu, free, lsblk, ip |
| CPU throughput and scheduling signals | 20–25 min | sysbench, mpstat, vmstat |
| File-based storage measurements | 20–30 min | fio |
| Network throughput and latency | 15–25 min | iperf3, ping, mtr |
| Reporting and interpretation | 20–30 min | Report template |

## Included scripts

The scripts are intentionally small and transparent. They do not install packages, change system configuration, or require root privileges.

- scripts/collect-baseline.sh: collects read-only guest inventory into a timestamped text file.
- scripts/run-cpu-lab.sh: runs bounded single-thread and multi-thread CPU tests.
- scripts/run-storage-lab.sh: creates a temporary test file inside the user's home directory, runs bounded read tests, then removes the test file while retaining result logs.
- scripts/run-network-lab.sh: runs bounded TCP, ping, and MTR tests only after the learner explicitly confirms endpoint authorisation.

All commands should be reviewed before use and adapted to the local course environment. The module does not require disclosure of provider credentials, customer data, or sensitive host identifiers.

## Reproducibility and interpretation

Run at least three trials for each selected workload. Preserve raw command output, report the median and full range, and record any competing workload or configuration difference. Do not compare unlike VM shapes as though they were identical. A guest-side benchmark describes what the guest observed during a particular test; it does not, by itself, identify a physical bottleneck or establish the behaviour of an entire provider.

No benchmark numbers are embedded as provider results. Learners generate and retain their own authorised measurements. This avoids presenting synthetic or unverified performance values as empirical observations.

## Safety summary

Run tests only on systems you own or are explicitly authorised to test. Obtain written permission before testing shared, university, customer, production, or third-party infrastructure. Storage tests write to a temporary file and consume I/O; network tests consume bandwidth. Use a quiet test window, start with the supplied bounded defaults, and stop if service health degrades. Never direct fio at a raw block device. Do not run high-volume tests against public iperf servers.

## Citation

Naderi, S. (2026). *A Reproducible VPS Evaluation Lab: CPU Scheduling, Storage I/O and Network Throughput* (Version 1.0.0). NegarNovin. CC BY 4.0.

## Contributions and support

Corrections, accessibility improvements, translations, and teaching adaptations are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening an issue or proposing a change.
