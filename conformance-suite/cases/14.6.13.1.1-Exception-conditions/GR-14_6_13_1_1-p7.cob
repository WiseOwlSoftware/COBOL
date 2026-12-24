      *>--- conformance-case
      *> id: GR-14_6_13_1_1-p7
      *> rules: [GR-14.6.13.1.1-p7]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.4.9, A.4.11, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.1. All provided -IMP names. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       >>TURN EC-ARGUMENT-IMP CHECKING ON
       >>TURN EC-BOUND-IMP CHECKING ON
       >>TURN EC-CONTINUE-IMP CHECKING ON
       >>TURN EC-DATA-IMP CHECKING ON
       >>TURN EC-EXTERNAL-IMP CHECKING ON
       >>TURN EC-FLOW-IMP CHECKING ON
       >>TURN EC-FUNCTION-IMP CHECKING ON
       >>TURN EC-I-O-IMP CHECKING ON
       >>TURN EC-LOCALE-IMP CHECKING ON
       >>TURN EC-MCS-IMP CHECKING ON
       >>TURN EC-OO-IMP CHECKING ON
       >>TURN EC-ORDER-IMP CHECKING ON
       >>TURN EC-OVERFLOW-IMP CHECKING ON
       >>TURN EC-PROGRAM-IMP CHECKING ON
       >>TURN EC-RANGE-IMP CHECKING ON
       >>TURN EC-RAISING-IMP CHECKING ON
       >>TURN EC-REPORT-IMP CHECKING ON
       >>TURN EC-SIZE-IMP CHECKING ON
       >>TURN EC-SORT-MERGE-IMP CHECKING ON
       >>TURN EC-STORAGE-IMP CHECKING ON
       >>TURN EC-VALIDATE-IMP CHECKING ON
       >>TURN EC-ARGUMENT EC-BOUND EC-CONTINUE EC-DATA CHECKING ON
       >>TURN EC-EXTERNAL EC-FLOW EC-FUNCTION EC-I-O EC-IMP CHECKING ON
       >>TURN EC-LOCALE EC-MCS EC-OO EC-ORDER EC-OVERFLOW CHECKING ON
       >>TURN EC-PROGRAM EC-RANGE EC-RAISING EC-REPORT CHECKING ON
       >>TURN EC-SIZE EC-SORT-MERGE EC-STORAGE CHECKING ON
       >>TURN EC-USER EC-VALIDATE EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. H1.
       PROCEDURE DIVISION.
       M.
           PERFORM
              CONTINUE
           WHEN EC-BOUND-IMP
              CONTINUE
           WHEN EC-CONTINUE
              CONTINUE
           WHEN EC-EXTERNAL-IMP
              CONTINUE
           WHEN EC-USER-A-b_9
              CONTINUE
           END-PERFORM.
           DISPLAY "ok".
           STOP RUN.
