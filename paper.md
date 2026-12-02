---
title: "A Reproducible VPS Evaluation Lab: CPU Scheduling, Storage I/O and Network Throughput"
tags:
  - Linux
  - virtual machines
  - systems administration
  - cloud computing
  - benchmarking
  - reproducibility
  - networking
authors:
  - name: Saeed Naderi
    affiliation: "Technical Operations, NegarNovin"
date: 2026-12-02
bibliography: paper.bib
---

## Summary

This submission describes a reusable, intermediate-level practical learning module for evaluating performance signals visible inside Linux virtual machines. The module guides learners through a reproducible guest-configuration record, CPU throughput and steal-time observations, file-based storage measurements, and bounded network throughput and latency tests. It combines a lesson plan, shell scripts, a reporting worksheet, safety requirements, and reflection questions. The source material is written in Markdown so instructors can adapt it, translate it, or integrate selected activities into existing computing courses.

The module is designed for a 90–150 minute session and can be used in undergraduate operating-systems, cloud-computing, or systems-administration teaching, as well as in professional development. It uses common open-source command-line tools: sysbench, fio, iperf3, sysstat, ping, and MTR.

## Statement of need

Virtual private servers and other virtual machines are widely used in computing education and IT operations, but short performance tests are often interpreted as if they were complete measurements of the underlying host or service. Learners need a structured way to record test conditions, distinguish performance indicators, repeat measurements, and state what guest-visible evidence cannot establish.

This module addresses that need through a bounded sequence of exercises. It does not attempt to rank infrastructure providers or produce universal benchmark scores. Instead, it teaches learners to design a controlled test, preserve raw output, report repeated trials, and separate measurement from interpretation and hypothesis.

## Module design and content

The lesson begins with a configuration inventory covering the guest operating system, kernel, vCPU count, memory, filesystem, disk layout, network interfaces, and tool versions. Learners then compare single-thread and multi-thread CPU throughput with sysbench while observing guest-visible CPU steal time using mpstat and vmstat. The accompanying explanation distinguishes throughput from scheduling delay and cautions that guest metrics cannot identify every host-side cause.

The storage activity uses fio against a dedicated temporary file in the learner's home directory. The supplied script checks available space, performs bounded sequential-read and random-read workloads, retains output logs, and removes the test file. It explicitly prohibits testing raw block devices or production/customer data paths. The network activity requires a second endpoint under the learner's control or explicit authorisation. It uses a single bounded TCP stream, reverse mode, ping, and MTR; the script requires an explicit authorisation variable before it runs.

Learners repeat selected workloads at least three times and complete a CSV worksheet recording environment details, tool versions, test parameters, measurements, and limitations. Reflection prompts address comparability, steal-time interpretation, storage workload differences, ICMP behaviour, and evidence quality. The module includes no fabricated performance values; learners report measurements from their own authorised environments.

## Intended use and reuse

The module is suitable for instructor-led labs or guided independent study by learners with basic Linux shell experience. It is intentionally modular: instructors can omit the network activity when an authorised second endpoint is unavailable, or split the exercises across multiple sessions. The Markdown source, scripts, and worksheet can be reused and adapted. Prose and learning materials are licensed CC BY 4.0; scripts and code snippets are licensed MIT.

## Prior use and limitations

The module is newly authored and has not yet been formally evaluated in a credit-bearing course. No learning-gain or student-outcome claims are made. Its value for adoption is its explicit sequence, reproducibility record, safe file-based and bounded test procedures, and discussion of measurement limitations. Guest-side results cannot expose the complete hypervisor scheduler, physical storage pool, or upstream network. Educators should adapt the test window and authorisation process to local policy.

The author's professional affiliation with NegarNovin is disclosed for transparency. The module is vendor-neutral and contains no provider performance measurements, product promotion, certification, or endorsement.

## References

The exercises use the official documentation and upstream projects for fio, iperf3, sysbench, and the Linux kernel proc filesystem (Naderi, 2026; see paper.bib).
