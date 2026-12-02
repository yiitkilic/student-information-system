# Week 1 Activity Report

**Course:** System Programming  
**Project:** Student Information System with Docker Containers  
**Student:** Yiğit Kılıç  
**Student ID:** 230304029  
**Reporting week:** 25 November – 1 December 2026  
**Submission/check-in date:** 2 December 2026  
**Time zone:** Europe/Istanbul (UTC+3)

## 1. Week 1 objectives

The first-week plan focused on establishing the project workspace and preparing the initial development environment. Expected activities included creating the GitHub repository and branch structure, preparing the initial README, LICENSE and .gitignore files, setting up the GitHub Projects board, creating the initial Dockerfile and Bash script structure, and recording regular GitHub activity.

## 2. Work recorded by the end of 1 December 2026

The GitHub repository was created on 1 December 2026 at approximately 01:02 (Europe/Istanbul). By the end of the reporting period, the repository contained the initial README.md, LICENSE and .gitignore files.

The repository history shows five commits before the end of 1 December (Europe/Istanbul). The history includes the initial repository commit and four temporary placeholder-file operations. Therefore, the raw count is five commits, but the four placeholder operations should not be presented as meaningful feature-development commits.

One issue, #1 “Initialize project structure”, had been opened by the end of 1 December. No pull request had yet been opened by the end of the reporting period. The subsequent project-foundation pull request (#2) was created on 2 December at approximately 01:34 (Europe/Istanbul), after the Week 1 period had ended.

At the Week 1 cut-off, the repository tree contained only README.md, LICENSE and .gitignore. The C++ source code, Dockerfile, Bash scripts, tests and CI configuration were added after the Week 1 cut-off, during the 2 December check-in day.

## 3. Week 1 activity target review

| Week 1 activity expectation | Recorded by 1 Dec 2026 | Status |
|---|---:|---|
| 5+ commits | 5 total; 4 were temporary placeholder operations | Partially met; meaningful commit quality needs improvement |
| 3+ issues | 1 issue | Not met |
| 2+ pull requests | 0 pull requests | Not met |

The initial SIS Development Board is part of the subsequent project-management work. Its creation time and the exact number of Week 1 status updates are not established by the repository commit history, so no Week 1 board-update count is claimed in this report.

## 4. Progress completed on the 2 December check-in day

After the Week 1 cut-off, the project was substantially developed. The following work is recorded in GitHub as of the 2 December check-in:

- The C++17 Student Information System CLI and PostgreSQL/libpqxx data layer were implemented, including CRUD operations, validation, logging and transaction handling.
- The Dockerfile, PostgreSQL and application container setup, private network, named volume and required Bash scripts were added.
- Unit, CLI-parser and PostgreSQL integration tests were expanded. The current suite contains 12 input-validation checks, 15 CLI-parser checks and 21 PostgreSQL integration checks (48 assertions in total).
- GitHub Actions CI, ShellCheck and Docker lifecycle/CLI smoke tests were configured and passed in the latest main-branch run (#91).
- At the report's 2 December check-in snapshot (before the later report-only audit PR #23), the repository had 14 merged pull requests (#2 and #10–#22) and 8 assignment issues (#1 and #3–#9). These are cumulative check-in-day totals; they do not change the 1 December cut-off figures above. PR #23 later amended the report wording and is not counted in this snapshot.
- A presentation, demo script, Q&A notes and submission package were prepared.

This section is a check-in-day update. These activities are not backdated or counted as Week 1 work completed by 1 December.

## 5. Week 1 deliverables status as of the 2 December check-in

| Week 1 deliverable | Status on 2 December 2026 | Note |
|---|---|---|
| GitHub repository with main and develop branches | Present | Both branches exist at check-in. Commit metadata uses the official student email; GitHub account registration email itself is private and cannot be independently verified here. |
| GitHub Projects board with initial tasks | Partly verified | The SIS Development Board is known to exist, but the initial task list and board update history cannot be audited through the available connection. |
| README.md, LICENSE, .gitignore | Complete | All three files are present. |
| Docker Hub account registered with school email | Not verified | The account owner must confirm the account and email. Public image publishing is a Week 2 activity. |
| Development environment ready (Ubuntu, Docker, compiler, libpqxx) | Partly verified | CI successfully builds and tests on Ubuntu with pinned libpqxx; the student's own WSL/Docker Desktop environment has not been verified. |
| Initial start.sh and stop.sh skeleton | Complete by check-in | The repository now contains full lifecycle scripts and a Dockerfile, not merely skeletons. |

The report itself is prepared and committed to the repository. The project guideline calls for a “First week activity report submission” on 2 December but does not identify the submission platform. No separate Blackboard/email submission receipt is recorded here; submit the attached Word report using the instructor's announced channel if a separate upload is required.

The Week 1 activity thresholds (5+ commits, 3+ issues, 2+ PRs) were below target at the strict 1 December cut-off: five raw commits (four temporary placeholder operations), one issue, and zero PRs. By the 2 December check-in-day snapshot, the cumulative totals had increased to eight assignment issues and fourteen merged PRs. Later activity is reported transparently and is not backdated.

## 6. Next steps

The next phase is to continue maintaining the GitHub Projects board and weekly Wiki notes, publish and verify the public Docker Hub image using the account owner's credentials, run the installation and Docker smoke test on the student's own WSL/Docker Desktop environment, and complete the remaining release and submission checks.

## 7. Evidence

- GitHub repository: https://github.com/yiitkilic/student-information-system
- Project foundation PR: https://github.com/yiitkilic/student-information-system/pull/2
- Latest main-branch CI run at report preparation: https://github.com/yiitkilic/student-information-system/actions/runs/46951209723
- Project issue tracker: https://github.com/yiitkilic/student-information-system/issues
- Pull request history: https://github.com/yiitkilic/student-information-system/pulls

---

*Prepared for the Week 1 check-in on 2 December 2026. GitHub timestamps were interpreted in Europe/Istanbul time (UTC+3). The report distinguishes the Week 1 cut-off from work completed on the check-in day.*
