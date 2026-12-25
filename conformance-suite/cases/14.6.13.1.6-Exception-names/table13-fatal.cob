      *>--- conformance-case
      *> id: table13-fatal
      *> rules: [GR-14.6.13.1.6-T13.43, GR-14.6.13.1.6-T13.3,
      *>    GR-14.6.13.1.6-T13.5, GR-14.6.13.1.6-T13.8,
      *>    GR-14.6.13.1.6-T13.21, GR-14.6.13.1.6-T13.24,
      *>    GR-14.6.13.1.6-T13.36, GR-14.6.13.1.6-T13.37,
      *>    GR-14.6.13.1.6-T13.38, GR-14.6.13.1.6-T13.41,
      *>    GR-14.6.13.1.6-p3, GR-14.6.13.1.6-T13.10,
      *>    GR-14.6.13.1.6-T13.14, GR-14.6.13.1.6-T13.22,
      *>    GR-14.6.13.1.6-T13.23, GR-14.6.13.1.6-T13.30,
      *>    GR-14.6.13.1.6-T13.40, GR-14.6.13.1.6-p2, GR-14.6.13.1.6-p4,
      *>    GR-14.6.13.1.6-T13.63, GR-14.6.13.1.6-T13.65,
      *>    GR-14.6.13.1.6-T13.66, GR-14.6.13.1.6-T13.67,
      *>    GR-14.6.13.1.6-T13.69, GR-14.6.13.1.6-T13.81,
      *>    GR-14.6.13.1.6-T13.85, GR-14.6.13.1.6-T13.86,
      *>    GR-14.6.13.1.6-T13.90, GR-14.6.13.1.6-T13.96,
      *>    GR-14.6.13.1.6-T13.97, GR-14.6.13.1.6-T13.98,
      *>    GR-14.6.13.1.6-T13.100, GR-14.6.13.1.6-T13.101,
      *>    GR-14.6.13.1.6-T13.102, GR-14.6.13.1.6-T13.103,
      *>    GR-14.6.13.1.6-T13.84, GR-14.6.13.1.6-T13.42,
      *>    GR-14.6.13.1.6-T13.45, GR-14.6.13.1.6-T13.46,
      *>    GR-14.6.13.1.6-T13.47, GR-14.6.13.1.6-T13.68,
      *>    GR-14.6.13.1.6-T13.80, GR-14.6.13.1.6-T13.82,
      *>    GR-14.6.13.1.6-T13.87, GR-14.6.13.1.6-T13.88,
      *>    GR-14.6.13.1.6-T13.106, GR-14.6.13.1.6-T13.109,
      *>    GR-14.6.13.1.6-T13.116, GR-14.6.13.1.6-T13.119,
      *>    GR-14.6.13.1.6-T13.121, GR-14.6.13.1.6-T13.127,
      *>    GR-14.6.13.1.6-T13.135, GR-14.6.13.1.6-T13.136,
      *>    GR-14.6.13.1.6-T13.143, GR-14.6.13.1.6-T13.146,
      *>    GR-14.6.13.1.6-T13.147, GR-14.6.13.1.6-T13.104,
      *>    GR-14.6.13.1.6-T13.110, GR-14.6.13.1.6-T13.112,
      *>    GR-14.6.13.1.6-T13.113, GR-14.6.13.1.6-T13.117,
      *>    GR-14.6.13.1.6-T13.138, GR-14.6.13.1.6-T13.140,
      *>    GR-14.6.13.1.6-T13.144, GR-14.6.13.1.6-T13.148,
      *>    GR-14.6.13.1.6-T13.160,
      *>    GR-14.6.13.1.6-T13.11, GR-14.6.13.1.6-T13.13,
      *>    GR-14.6.13.1.6-T13.26, GR-14.6.13.1.6-T13.27,
      *>    GR-14.6.13.1.6-T13.28, GR-14.6.13.1.6-T13.31,
      *>    GR-14.6.13.1.6-T13.32, GR-14.6.13.1.6-T13.39,
      *>    GR-14.6.13.1.6-T13.126, GR-14.6.13.1.6-T13.134,
      *>    GR-14.6.13.1.6-T13.139, GR-14.6.13.1.6-T13.141,
      *>    GR-14.6.13.1.6-T13.142, GR-14.6.13.1.1-p6,
      *>    GR-14.6.13.1.6-T13.2, GR-14.6.13.1.6-T13.79,
      *>    GR-14.6.13.1.6-T13.95, GR-14.6.13.1.6-T13.107]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-25, A.4.3, A.4.4, A.4.9, A.4.11, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6. Fatal names of Table 13 raised in a unit
      *> under PROPAGATE ON. An output test: the program must translate
      *> and run at 2023 and DISPLAY exactly the lines its .out holds.
      *> Fails if a name of the table is unknown, is subordinate to
      *> another level-2 name (its declarative then prints that word)
      *> or is not fatal: RAISE then goes on in the raising unit,
      *> which prints NOT FATAL (14.6.13.1.3, 14.6.13.1.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13FT.
       >>TURN EC-ALL CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT.
       D1-P.
           DISPLAY "ARGUMENT "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       D2-P.
           DISPLAY "BOUND "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA.
       D3-P.
           DISPLAY "DATA "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL.
       D4-P.
           DISPLAY "EXTERNAL "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D5 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       D5-P.
           DISPLAY "FLOW "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D6 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION.
       D6-P.
           DISPLAY "FUNCTION "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D7 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE.
       D7-P.
           DISPLAY "LOCALE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D8 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D8-P.
           DISPLAY "OO "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D9 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER.
       D9-P.
           DISPLAY "ORDER "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D10 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       D10-P.
           DISPLAY "PROGRAM "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D11 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING.
       D11-P.
           DISPLAY "RAISING "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D12 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE.
       D12-P.
           DISPLAY "RANGE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D13 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT.
       D13-P.
           DISPLAY "REPORT "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D14 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D14-P.
           DISPLAY "SIZE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D15 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE.
       D15-P.
           DISPLAY "SORT-MERGE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       D16 SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D16-P.
           DISPLAY "VALIDATE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM 67 TIMES
               ADD 1 TO N
               CALL "T13FTS" USING N
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM T13FT.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13FTS.
       >>TURN EC-ALL CHECKING ON
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
       M1.
           EVALUATE N
           WHEN 1
               RAISE EXCEPTION EC-ARGUMENT-FUNCTION
           WHEN 2
               RAISE EXCEPTION EC-BOUND-ODO
           WHEN 3
               RAISE EXCEPTION EC-BOUND-PTR
           WHEN 4
               RAISE EXCEPTION EC-BOUND-REF-MOD
           WHEN 5
               RAISE EXCEPTION EC-BOUND-SUBSCRIPT
           WHEN 6
               RAISE EXCEPTION EC-BOUND-TABLE-LIMIT
           WHEN 7
               RAISE EXCEPTION EC-DATA-INCOMPATIBLE
           WHEN 8
               RAISE EXCEPTION EC-DATA-NOT-FINITE
           WHEN 9
               RAISE EXCEPTION EC-DATA-OVERFLOW
           WHEN 10
               RAISE EXCEPTION EC-DATA-PTR-NULL
           WHEN 11
               RAISE EXCEPTION EC-EXTERNAL-DATA-MISMATCH
           WHEN 12
               RAISE EXCEPTION EC-EXTERNAL-FILE-MISMATCH
           WHEN 13
               RAISE EXCEPTION EC-EXTERNAL-FORMAT-CONFLICT
           WHEN 14
               RAISE EXCEPTION EC-FLOW-APPLY-COMMIT
           WHEN 15
               RAISE EXCEPTION EC-FLOW-COMMIT
           WHEN 16
               RAISE EXCEPTION EC-FLOW-RELEASE
           WHEN 17
               RAISE EXCEPTION EC-FLOW-REPORT
           WHEN 18
               RAISE EXCEPTION EC-FLOW-RETURN
           WHEN 19
               RAISE EXCEPTION EC-FLOW-ROLLBACK
           WHEN 20
               RAISE EXCEPTION EC-FLOW-SEARCH
           WHEN 21
               RAISE EXCEPTION EC-FLOW-USE
           WHEN 22
               RAISE EXCEPTION EC-FUNCTION-ARG-OMITTED
           WHEN 23
               RAISE EXCEPTION EC-FUNCTION-NOT-FOUND
           WHEN 24
               RAISE EXCEPTION EC-FUNCTION-PTR-INVALID
           WHEN 25
               RAISE EXCEPTION EC-FUNCTION-PTR-NULL
           WHEN 26
               RAISE EXCEPTION EC-LOCALE-INCOMPATIBLE
           WHEN 27
               RAISE EXCEPTION EC-LOCALE-INVALID
           WHEN 28
               RAISE EXCEPTION EC-LOCALE-INVALID-PTR
           WHEN 29
               RAISE EXCEPTION EC-LOCALE-MISSING
           WHEN 30
               RAISE EXCEPTION EC-LOCALE-SIZE
           WHEN 31
               RAISE EXCEPTION EC-OO-ARG-OMITTED
           WHEN 32
               RAISE EXCEPTION EC-OO-CONFORMANCE
           WHEN 33
               RAISE EXCEPTION EC-OO-EXCEPTION
           WHEN 34
               RAISE EXCEPTION EC-OO-METHOD
           WHEN 35
               RAISE EXCEPTION EC-OO-NULL
           WHEN 36
               RAISE EXCEPTION EC-OO-RESOURCE
           WHEN 37
               RAISE EXCEPTION EC-OO-UNIVERSAL
           WHEN 38
               RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED
           WHEN 39
               RAISE EXCEPTION EC-PROGRAM-ARG-MISMATCH
           WHEN 40
               RAISE EXCEPTION EC-PROGRAM-ARG-OMITTED
           WHEN 41
               RAISE EXCEPTION EC-PROGRAM-CANCEL-ACTIVE
           WHEN 42
               RAISE EXCEPTION EC-PROGRAM-NOT-FOUND
           WHEN 43
               RAISE EXCEPTION EC-PROGRAM-PTR-NULL
           WHEN 44
               RAISE EXCEPTION EC-PROGRAM-RECURSIVE-CALL
           WHEN 45
               RAISE EXCEPTION EC-PROGRAM-RESOURCES
           WHEN 46
               RAISE EXCEPTION EC-RAISING-NOT-SPECIFIED
           WHEN 47
               RAISE EXCEPTION EC-RANGE-INDEX
           WHEN 48
               RAISE EXCEPTION EC-RANGE-INSPECT-SIZE
           WHEN 49
               RAISE EXCEPTION EC-RANGE-PERFORM-VARYING
           WHEN 50
               RAISE EXCEPTION EC-RANGE-PTR
           WHEN 51
               RAISE EXCEPTION EC-REPORT-ACTIVE
           WHEN 52
               RAISE EXCEPTION EC-REPORT-FILE-MODE
           WHEN 53
               RAISE EXCEPTION EC-REPORT-INACTIVE
           WHEN 54
               RAISE EXCEPTION EC-REPORT-SUM-SIZE
           WHEN 55
               RAISE EXCEPTION EC-REPORT-VARYING
           WHEN 56
               RAISE EXCEPTION EC-SIZE-ADDRESS
           WHEN 57
               RAISE EXCEPTION EC-SIZE-EXPONENTIATION
           WHEN 58
               RAISE EXCEPTION EC-SIZE-OVERFLOW
           WHEN 59
               RAISE EXCEPTION EC-SIZE-TRUNCATION
           WHEN 60
               RAISE EXCEPTION EC-SIZE-UNDERFLOW
           WHEN 61
               RAISE EXCEPTION EC-SIZE-ZERO-DIVIDE
           WHEN 62
               RAISE EXCEPTION EC-SORT-MERGE-ACTIVE
           WHEN 63
               RAISE EXCEPTION EC-SORT-MERGE-FILE-OPEN
           WHEN 64
               RAISE EXCEPTION EC-SORT-MERGE-RELEASE
           WHEN 65
               RAISE EXCEPTION EC-SORT-MERGE-RETURN
           WHEN 66
               RAISE EXCEPTION EC-SORT-MERGE-SEQUENCE
           WHEN 67
               RAISE EXCEPTION EC-VALIDATE-VARYING
           END-EVALUATE.
           DISPLAY "NOT FATAL".
           GOBACK.
       END PROGRAM T13FTS.
