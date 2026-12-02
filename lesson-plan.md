# Lesson plan: A Reproducible VPS Evaluation Lab

## 1. Audience, prerequisites, and delivery

This module is intended for intermediate computing learners, undergraduate students in operating-systems or cloud-computing courses, and IT practitioners developing Linux systems-administration skills. Learners should be comfortable using a shell, reading command output, and understanding basic concepts such as CPU cores, filesystems, IP addresses, and network latency.

**Duration:** 90–150 minutes. The instructor may divide the material into two sessions. Learners may work individually or in pairs.

**Environment:** a Linux guest VM with shell access. Debian or Ubuntu package names are used in examples, but equivalent packages can be used on other distributions. A second network endpoint is required only for the network exercise.

### Learning objectives

By the end of the session, learners can document a VM baseline; distinguish CPU throughput from guest-visible CPU steal time; run file-based storage tests and report bandwidth, IOPS, and latency separately; measure network throughput in both directions; compare repeated results using median and range; and state the limitations of guest-level measurements.

### Assessment evidence

Each learner submits a completed [report template](REPORT-TEMPLATE.csv), raw command output for selected trials, and short written responses to the reflection questions in Section 7. A successful submission is reproducible and cautious in its interpretation; it is not judged by achieving a particular benchmark score.

## 2. Authorisation and operational safety

This is a measurement exercise, not a stress test. Learners must run it only on a virtual machine they own or are explicitly authorised to test. Obtain written permission before testing customer systems, production workloads, shared hosts, university clusters, or any third-party endpoint. The network endpoint operator must explicitly authorise the iperf3, ping, and MTR tests.

The supplied defaults are deliberately bounded: CPU tests run for 60 seconds; fio read tests run for 30 seconds after creating a temporary 1 GiB file; the network script uses one TCP stream for at most 30 seconds, then 100 ping and MTR probes. These workloads still consume CPU, disk I/O, storage capacity, and network bandwidth. Use a quiet test window, notify affected operators, and stop if service health degrades. Never direct fio at a raw block device or mounted production volume. Do not use public iperf endpoints for high-volume or repeated testing.

The scripts do not install software or change system configuration. They do not require root privileges. Package installation, where needed, should be performed by the VM owner according to local policy.

## 3. Prepare the environment and record a baseline (15–20 minutes)

Use a dedicated test VM or a pre-approved training VM. Before running benchmarks, record the timestamp and timezone, environment/region label, guest OS and kernel, vCPU count, RAM, filesystem, disk size, and network interfaces. Avoid including passwords, API keys, customer identifiers, or public IP addresses in a report that will be shared outside the class.

Run the following read-only inventory commands:

    uname -a
    cat /etc/os-release
    date -Is
    lscpu
    free -h
    lsblk -o NAME,SIZE,TYPE,ROTA,FSTYPE,MOUNTPOINT
    df -hT
    ip -br addr
    ip route

Some minimal images may not include every command. Learners should record missing tools rather than silently omit them. The included baseline collector can capture the same read-only inventory:

    chmod +x scripts/collect-baseline.sh
    ./scripts/collect-baseline.sh

Install or request these tools from the distribution package manager, if absent: sysbench, fio, iperf3, sysstat (for mpstat), and mtr. Record tool versions. Do not install packages on a production VM without the owner's approval.

**Instructor prompt:** Which configuration fields would another learner need to reproduce the experiment? Which fields are not visible from inside a guest VM?

## 4. CPU throughput and scheduling signals (20–25 minutes)

CPU throughput and CPU scheduling delay are related but distinct. A benchmark reports how quickly a defined workload completed. Guest-visible %steal is the portion of time a virtual CPU was ready to run but was not scheduled by the hypervisor, as reported by the guest kernel. Neither metric alone identifies the underlying cause.

Observe CPU state counters before and during the workload:

    mpstat -P ALL 1 60
    vmstat 1 60

Then run one-thread and multi-thread CPU tests:

    sysbench cpu --threads=1 --time=60 --cpu-max-prime=20000 run
    sysbench cpu --threads=4 --time=60 --cpu-max-prime=20000 run

The included script captures these commands and their output:

    chmod +x scripts/run-cpu-lab.sh
    DURATION=60 THREADS=4 ./scripts/run-cpu-lab.sh

Repeat each selected workload at least three times. Record events per second, elapsed time, thread count, vCPU count, timestamp, and observed steal time. Keep sysbench versions and parameters the same across comparisons.

**Interpretation prompt:** If multi-thread throughput is lower than expected while steal time rises, what does the guest evidence support? What would require host-side telemetry? Discuss CPU quotas, scheduling contention, topology, and concurrent workloads as possible explanations rather than treating any one as proven.

## 5. Storage I/O using a temporary file (20–30 minutes)

fio can generate controlled workloads and report bandwidth, IOPS, and completion-latency distributions. This activity uses a dedicated temporary file inside a new directory under the learner's home directory. It does not write to a raw block device.

Before running the script, check available space:

    df -h "$HOME"

Run:

    chmod +x scripts/run-storage-lab.sh
    ./scripts/run-storage-lab.sh

The script creates a 1 GiB test file inside a timestamped directory under $HOME, performs a sequential read and a small-block random read, and removes the test file when it exits. Result logs remain in the directory. It checks free space first and refuses to continue if required space is unavailable.

Identify workload type, block size, queue depth, runtime, bandwidth or IOPS, and completion-latency percentiles in the raw fio output. Sequential MB/s and random IOPS represent different workload patterns and must be reported separately. Queue depth affects latency and throughput; keep it fixed for comparisons.

**Safety reminder:** never point fio at /dev/sdX, /dev/vdX, a mounted production volume, or a customer data path. Even file-based tests can affect a shared storage pool. A guest-side result does not identify the physical device or competing tenants.

**Instructor prompt:** Why can two tests on the same VM report very different storage results? Consider block size, queue depth, caching, shared storage, and other workloads.

## 6. Network throughput, latency, and route observations (15–25 minutes)

The exercise requires two endpoints under the learner's control or explicit authorisation: one running an iperf3 server and one acting as the client. A remote host must not be used merely because it accepts a connection.

On the authorised server:

    iperf3 -s

On the VM under test, set the server address and explicitly confirm permission:

    chmod +x scripts/run-network-lab.sh
    SERVER=192.0.2.10 I_HAVE_PERMISSION=yes ./scripts/run-network-lab.sh

Replace the example address with the actual address supplied by the endpoint operator. The script refuses to run unless I_HAVE_PERMISSION=yes is set. It uses one TCP stream, a 30-second limit, reverse mode, 100 ping probes, and a bounded MTR run. It stores raw outputs in a timestamped directory. The script does not use UDP or parallel streams.

Record throughput in both directions, ping round-trip latency and loss, and MTR route notes. A single TCP test can be affected by client CPU, congestion, TCP settings, route changes, and remote endpoint capacity. Intermediate-hop ICMP loss does not necessarily mean end-to-end packet loss when the destination shows no loss; routers may rate-limit ICMP responses.

**Instructor prompt:** What can a single iperf3 run establish? What additional observations would help separate endpoint limitations from path behaviour?

## 7. Reporting, interpretation, and reflection (20–30 minutes)

Preserve raw output and complete [REPORT-TEMPLATE.csv](REPORT-TEMPLATE.csv). Use one record per trial. For each workload, report the median and full range across at least three trials. State any competing workload, configuration difference, tool version, or missing measurement.

Use precise language:

- **Measurement:** “Median TCP throughput was 420 Mb/s across three authorised trials.”
- **Interpretation:** “The reverse-direction throughput was lower under the tested conditions.”
- **Hypothesis:** “The difference may be associated with route asymmetry or endpoint capacity; additional evidence is required.”

The numeric sentence above is a wording example only, not a result from this module or a provider benchmark. Learners must report only their own measured values.

### Reflection questions

1. Identify at least four configuration differences that could make two VM tests non-comparable.
2. If CPU throughput falls while %steal rises, what can be concluded from guest measurements, and what remains unknown?
3. Why should sequential MB/s and random IOPS be reported separately?
4. If MTR reports loss at an intermediate hop but the destination shows no loss, give two plausible explanations.
5. Choose one statement from the report and label it as a measurement, interpretation, or hypothesis. What further evidence would strengthen it?
6. Which operational safeguards were needed before the tests could be run, and who authorised them?

## 8. Reproducibility and limitations

A meaningful comparison requires comparable VM shapes, operating-system images, filesystem choices, test duration, command parameters, endpoint locations, and tool versions. Even then, results vary with time and competing workloads. Repeat tests and report median and range rather than the best run.

Guest measurements expose only the guest's view. They do not reveal all hypervisor scheduling decisions, host CPU readiness, storage-pool contention, physical network paths, or activity by other tenants. Elevated steal time may justify investigation, but it does not by itself prove a provider-side fault. Intermediate-hop ICMP loss can reflect rate limiting rather than packet forwarding loss. These limitations should appear in the learner's report.

## 9. References

- fio documentation: https://fio.readthedocs.io/en/latest/
- ESnet iperf3 documentation: https://software.es.net/iperf/
- sysbench project: https://github.com/akopytov/sysbench
- Linux kernel proc filesystem documentation: https://docs.kernel.org/filesystems/proc.html

## 10. License and disclosure

The prose and teaching materials in this repository are licensed under CC BY 4.0; scripts and code snippets are licensed under the MIT License. Attribution is required for reuse. The author's professional affiliation with NegarNovin is disclosed. The module is vendor-neutral and contains no provider ranking, product review, or certification claim.

This module has not yet been formally evaluated in a credit-bearing course. No empirical claims about learning gains are made. Educators adopting it are encouraged to report corrections, adaptations, and evidence from their own teaching through the repository issue tracker.
