*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb347-rewrite-subordinate-item
*> rules: [SR-14.9.35.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.35.3 syntax rule 1: "Record-name-1 is the name of a logical record in the
*> file section of the data division and may be qualified."
*> A 05 item subordinate to a record is not itself a logical record, so it is not a record-name-1.
*> Accepted, REWRITE IR-DATA replaced the record with the 5-byte subordinate item.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n5.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O IOF.
           READ IOF AT END CONTINUE END-READ.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
           REWRITE IR-DATA.
           CLOSE IOF.
           STOP RUN.
*>--- test
*> id: apply-commit-rewrite-lock
*> rules: [SR-14.9.35.3-5]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-14.9.35.3-5.
*> THE RULE (ISO 14.9.35.3 SR5): "If the rewrite file is subject to an APPLY COMMIT clause, neither the WITH
*> LOCK phrase nor the WITH NO LOCK phrase shall be specified."
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
*> REWRITE's FILE phrase is a different decline (Annex A.4.13 item 2); this fixture writes `REWRITE record-name`,
*> the mandatory alternative, so the only refusal it can draw is SR5's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCREWRL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcrewrl.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN I-O F.
           READ F
               AT END CONTINUE
           END-READ.
           REWRITE F-REC WITH LOCK.
           CLOSE F.
           STOP RUN.
