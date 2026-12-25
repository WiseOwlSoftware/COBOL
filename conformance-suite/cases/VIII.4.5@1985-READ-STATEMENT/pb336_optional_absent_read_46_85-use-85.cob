      *>--- conformance-case
      *> id: pb336_optional_absent_read_46_85-use-85
      *> rules: [1985-GR-VIII.4.5.4-3, 1985-GR-VIII.4.5.4-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of the relative leg (3) of pb336_optional_absent_read_46_85. §1985:VIII.4.5.4 GR3: "The
      *> execution of the READ statement causes the value of the I-O status associated with file-name-1 to be updated." The OPEN of
      *> the absent OPTIONAL file RLA answers 05, the first READ NEXT 10 (its AT END phrase runs, no USE procedure), and the READ
      *> after it 46, the one critical status of the run, shown by the USE procedure of RLA, which ends the run unit with STOP RUN
      *> (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> ISO 14.9.30.4 GR21 first sentence -- "For a sequential READ statement, if the
      *> previous READ or START statement for the file connector was unsuccessful, then
      *> the READ statement is unsuccessful and the I-O status is set to '46'" -- against
      *> 9.1.13.4 item 1 c), which scopes '10' to a sequential READ "attempted FOR THE
      *> FIRST TIME on a file described as optional and the physical file is not present".
      *> The '10' arm is itself an unsuccessful READ, so GR21 governs every READ after it.
      *> kb/Work PB336. This is the 1985 twin of tests/conformance/2023/pb336_optional_
      *> absent_read_46.cob: the rule is version-invariant (no edition marker on 14.9.30.4
      *> GR21, on 9.1.13.4 or on 9.1.13.5, and Annex E lists no change to any of them), and
      *> the runtime connectors carry no edition gating, so the OLDEST supported edition is
      *> where a regression would show first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33685U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQA ASSIGN TO "pb33685a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SQP ASSIGN TO "pb33685p.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PS.
           SELECT OPTIONAL RLA ASSIGN TO "pb33685r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS RS.
           SELECT OPTIONAL IXA ASSIGN TO "pb33685x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               FILE STATUS IS XS.
       DATA DIVISION.
       FILE SECTION.
       FD SQA.
       01 SQA-REC PIC X(10).
       FD SQP.
       01 SQP-REC PIC X(10).
       FD RLA.
       01 RLA-REC PIC X(10).
       FD IXA.
       01 IXA-REC.
          05 XK PIC X(4).
          05 FILLER PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 PS PIC XX.
       01 RS PIC XX.
       01 XS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       RLA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RLA.
       RLA-ERR-PARA.
           DISPLAY "REL-ABSENT R2=" RS
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RLA
           DISPLAY "REL-ABSENT OPEN=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "REL-ABSENT R1=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "NOT REACHED"
           STOP RUN.
