      *>--- conformance-case
      *> id: table13-implementor-names
      *> rules: [GR-14.6.13.1.6-T13.4, GR-14.6.13.1.6-T13.7,
      *>     GR-14.6.13.1.6-T13.16, GR-14.6.13.1.6-T13.20,
      *>     GR-14.6.13.1.6-T13.29, GR-14.6.13.1.6-T13.35,
      *>     GR-14.6.13.1.6-T13.44, GR-14.6.13.1.6-T13.53,
      *>     GR-14.6.13.1.6-T13.64, GR-14.6.13.1.6-T13.72,
      *>     GR-14.6.13.1.6-T13.83, GR-14.6.13.1.6-T13.89,
      *>     GR-14.6.13.1.6-T13.92, GR-14.6.13.1.6-T13.99,
      *>     GR-14.6.13.1.6-T13.105, GR-14.6.13.1.6-T13.108,
      *>     GR-14.6.13.1.6-T13.120, GR-14.6.13.1.6-T13.137,
      *>     GR-14.6.13.1.6-T13.145, GR-14.6.13.1.6-T13.150,
      *>     GR-14.6.13.1.6-T13.158]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.4.9, A.4.11, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 Table 13: the exception-names of category
      *> Imp. 14.6.13.1.1 adds the suffix -IMP to "the end of all of
      *> the level-2 exception names with the exception of EC-IMP and
      *> EC-USER" and leaves "the action to be taken, the fatality,
      *> and when any of these exceptions are raised" to the
      *> implementor. What the text decides is that each is an
      *> exception-name: TURN enables and disables its checking, a USE
      *> statement and the WHEN phrase of a PERFORM statement select
      *> it, RAISE names it. The RAISE statements are not executed.
      *> Fails if a name is not in the table: the program is refused.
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
       >>TURN EC-RAISING-IMP CHECKING ON
       >>TURN EC-RANGE-IMP CHECKING ON
       >>TURN EC-REPORT-IMP CHECKING ON
       >>TURN EC-SIZE-IMP CHECKING ON
       >>TURN EC-SORT-MERGE-IMP CHECKING ON
       >>TURN EC-STORAGE-IMP CHECKING ON
       >>TURN EC-VALIDATE-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13IMPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-IMP.
       D1-P.
           DISPLAY "NOT RAISED 1".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-IMP.
       D2-P.
           DISPLAY "NOT RAISED 2".
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE-IMP.
       D3-P.
           DISPLAY "NOT RAISED 3".
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-IMP.
       D4-P.
           DISPLAY "NOT RAISED 4".
       D5 SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-IMP.
       D5-P.
           DISPLAY "NOT RAISED 5".
       D6 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-IMP.
       D6-P.
           DISPLAY "NOT RAISED 6".
       D7 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-IMP.
       D7-P.
           DISPLAY "NOT RAISED 7".
       D8 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-IMP.
       D8-P.
           DISPLAY "NOT RAISED 8".
       D9 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-IMP.
       D9-P.
           DISPLAY "NOT RAISED 9".
       D10 SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS-IMP.
       D10-P.
           DISPLAY "NOT RAISED 10".
       D11 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-IMP.
       D11-P.
           DISPLAY "NOT RAISED 11".
       D12 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-IMP.
       D12-P.
           DISPLAY "NOT RAISED 12".
       D13 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-IMP.
       D13-P.
           DISPLAY "NOT RAISED 13".
       D14 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-IMP.
       D14-P.
           DISPLAY "NOT RAISED 14".
       D15 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING-IMP.
       D15-P.
           DISPLAY "NOT RAISED 15".
       D16 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-IMP.
       D16-P.
           DISPLAY "NOT RAISED 16".
       D17 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-IMP.
       D17-P.
           DISPLAY "NOT RAISED 17".
       D18 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-IMP.
       D18-P.
           DISPLAY "NOT RAISED 18".
       D19 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-IMP.
       D19-P.
           DISPLAY "NOT RAISED 19".
       D20 SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-IMP.
       D20-P.
           DISPLAY "NOT RAISED 20".
       D21 SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-IMP.
       D21-P.
           DISPLAY "NOT RAISED 21".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM
               EVALUATE N
               WHEN 1
                   RAISE EXCEPTION EC-ARGUMENT-IMP
               WHEN 2
                   RAISE EXCEPTION EC-BOUND-IMP
               WHEN 3
                   RAISE EXCEPTION EC-CONTINUE-IMP
               WHEN 4
                   RAISE EXCEPTION EC-DATA-IMP
               WHEN 5
                   RAISE EXCEPTION EC-EXTERNAL-IMP
               WHEN 6
                   RAISE EXCEPTION EC-FLOW-IMP
               WHEN 7
                   RAISE EXCEPTION EC-FUNCTION-IMP
               WHEN 8
                   RAISE EXCEPTION EC-I-O-IMP
               WHEN 9
                   RAISE EXCEPTION EC-LOCALE-IMP
               WHEN 10
                   RAISE EXCEPTION EC-MCS-IMP
               WHEN 11
                   RAISE EXCEPTION EC-OO-IMP
               WHEN 12
                   RAISE EXCEPTION EC-ORDER-IMP
               WHEN 13
                   RAISE EXCEPTION EC-OVERFLOW-IMP
               WHEN 14
                   RAISE EXCEPTION EC-PROGRAM-IMP
               WHEN 15
                   RAISE EXCEPTION EC-RAISING-IMP
               WHEN 16
                   RAISE EXCEPTION EC-RANGE-IMP
               WHEN 17
                   RAISE EXCEPTION EC-REPORT-IMP
               WHEN 18
                   RAISE EXCEPTION EC-SIZE-IMP
               WHEN 19
                   RAISE EXCEPTION EC-SORT-MERGE-IMP
               WHEN 20
                   RAISE EXCEPTION EC-STORAGE-IMP
               WHEN 21
                   RAISE EXCEPTION EC-VALIDATE-IMP
               WHEN OTHER
                   DISPLAY "NO NAME SELECTED"
               END-EVALUATE
           WHEN EC-ARGUMENT-IMP
               DISPLAY "WHEN 1"
           WHEN EC-BOUND-IMP
               DISPLAY "WHEN 2"
           WHEN EC-CONTINUE-IMP
               DISPLAY "WHEN 3"
           WHEN EC-DATA-IMP
               DISPLAY "WHEN 4"
           WHEN EC-EXTERNAL-IMP
               DISPLAY "WHEN 5"
           WHEN EC-FLOW-IMP
               DISPLAY "WHEN 6"
           WHEN EC-FUNCTION-IMP
               DISPLAY "WHEN 7"
           WHEN EC-I-O-IMP
               DISPLAY "WHEN 8"
           WHEN EC-LOCALE-IMP
               DISPLAY "WHEN 9"
           WHEN EC-MCS-IMP
               DISPLAY "WHEN 10"
           WHEN EC-OO-IMP
               DISPLAY "WHEN 11"
           WHEN EC-ORDER-IMP
               DISPLAY "WHEN 12"
           WHEN EC-OVERFLOW-IMP
               DISPLAY "WHEN 13"
           WHEN EC-PROGRAM-IMP
               DISPLAY "WHEN 14"
           WHEN EC-RAISING-IMP
               DISPLAY "WHEN 15"
           WHEN EC-RANGE-IMP
               DISPLAY "WHEN 16"
           WHEN EC-REPORT-IMP
               DISPLAY "WHEN 17"
           WHEN EC-SIZE-IMP
               DISPLAY "WHEN 18"
           WHEN EC-SORT-MERGE-IMP
               DISPLAY "WHEN 19"
           WHEN EC-STORAGE-IMP
               DISPLAY "WHEN 20"
           WHEN EC-VALIDATE-IMP
               DISPLAY "WHEN 21"
           END-PERFORM
       >>TURN EC-ARGUMENT-IMP CHECKING OFF
       >>TURN EC-BOUND-IMP CHECKING OFF
       >>TURN EC-CONTINUE-IMP CHECKING OFF
       >>TURN EC-DATA-IMP CHECKING OFF
       >>TURN EC-EXTERNAL-IMP CHECKING OFF
       >>TURN EC-FLOW-IMP CHECKING OFF
       >>TURN EC-FUNCTION-IMP CHECKING OFF
       >>TURN EC-I-O-IMP CHECKING OFF
       >>TURN EC-LOCALE-IMP CHECKING OFF
       >>TURN EC-MCS-IMP CHECKING OFF
       >>TURN EC-OO-IMP CHECKING OFF
       >>TURN EC-ORDER-IMP CHECKING OFF
       >>TURN EC-OVERFLOW-IMP CHECKING OFF
       >>TURN EC-PROGRAM-IMP CHECKING OFF
       >>TURN EC-RAISING-IMP CHECKING OFF
       >>TURN EC-RANGE-IMP CHECKING OFF
       >>TURN EC-REPORT-IMP CHECKING OFF
       >>TURN EC-SIZE-IMP CHECKING OFF
       >>TURN EC-SORT-MERGE-IMP CHECKING OFF
       >>TURN EC-STORAGE-IMP CHECKING OFF
       >>TURN EC-VALIDATE-IMP CHECKING OFF
           DISPLAY "DONE"
           STOP RUN.
