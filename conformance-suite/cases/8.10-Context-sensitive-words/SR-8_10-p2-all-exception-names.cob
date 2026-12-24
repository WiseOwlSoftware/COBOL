      *>--- conformance-case
      *> id: SR-8_10-p2-all-exception-names
      *> rules: [SR-8.10-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-6, A.3-25, A.4.2, A.4.3, A.4.4, A.4.7, A.4.9, A.4.11, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. Every EC- spelling is a user-defined word outside
      *> its context. An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 SEEN-COUNT PIC 9(3) VALUE 0.
       01 EC-I-O-WARNING PIC 9(3) VALUE 1.
       01 EC-PROGRAM-EXCEPTIONS PIC 9(3) VALUE 2.
       01 EC-ALL PIC 9(3) VALUE 3.
       01 EC-PROGRAM PIC 9(3) VALUE 4.
       01 EC-PROGRAM-ARG-OMITTED PIC 9(3) VALUE 5.
       01 EC-PROGRAM-NOT-FOUND PIC 9(3) VALUE 6.
       01 EC-RANGE-INDEX PIC 9(3) VALUE 7.
       01 EC-BOUND-REF-MOD PIC 9(3) VALUE 8.
       01 EC-I-O PIC 9(3) VALUE 9.
       01 EC-LOCALE-MISSING PIC 9(3) VALUE 10.
       01 EC-LOCALE-INVALID PIC 9(3) VALUE 11.
       01 EC-BOUND-SUBSCRIPT PIC 9(3) VALUE 12.
       01 EC-FUNCTION-NOT-FOUND PIC 9(3) VALUE 13.
       01 EC-PROGRAM-RESOURCES PIC 9(3) VALUE 14.
       01 EC-FUNCTION-PTR-NULL PIC 9(3) VALUE 15.
       01 EC-FUNCTION-ARG-OMITTED PIC 9(3) VALUE 16.
       01 EC-OO-CONFORMANCE PIC 9(3) VALUE 17.
       01 EC-BOUND-OVERFLOW PIC 9(3) VALUE 18.
       01 EC-BOUND-TABLE-LIMIT PIC 9(3) VALUE 19.
       01 EC-STORAGE-NOT-AVAIL PIC 9(3) VALUE 20.
       01 EC-SIZE-EXPONENTIATION PIC 9(3) VALUE 21.
       01 EC-DATA-INCOMPATIBLE PIC 9(3) VALUE 22.
       01 EC-SIZE-OVERFLOW PIC 9(3) VALUE 23.
       01 EC-SIZE-UNDERFLOW PIC 9(3) VALUE 24.
       01 EC-LOCALE-INCOMPATIBLE PIC 9(3) VALUE 25.
       01 EC-I-O-AT-END PIC 9(3) VALUE 26.
       01 EC-I-O-INVALID-KEY PIC 9(3) VALUE 27.
       01 EC-I-O-PERMANENT-ERROR PIC 9(3) VALUE 28.
       01 EC-I-O-LOGIC-ERROR PIC 9(3) VALUE 29.
       01 EC-I-O-RECORD-OPERATION PIC 9(3) VALUE 30.
       01 EC-I-O-FILE-SHARING PIC 9(3) VALUE 31.
       01 EC-I-O-RECORD-CONTENT PIC 9(3) VALUE 32.
       01 EC-I-O-IMP PIC 9(3) VALUE 33.
       01 EC-FLOW-APPLY PIC 9(3) VALUE 34.
       01 EC-FLOW-COMMIT PIC 9(3) VALUE 35.
       01 EC-FLOW-ROLLBACK PIC 9(3) VALUE 36.
       01 EC-OO-METHOD PIC 9(3) VALUE 37.
       01 EC-SIZE-TRUNCATION PIC 9(3) VALUE 38.
       01 EC-FLOW-APPLY-COMMIT PIC 9(3) VALUE 39.
       01 EC-DATA-PTR-NULL PIC 9(3) VALUE 40.
       01 EC-BOUND-PTR PIC 9(3) VALUE 41.
       01 EC-REPORT-COLUMN-OVERLAP PIC 9(3) VALUE 42.
       01 EC-REPORT-PAGE-WIDTH PIC 9(3) VALUE 43.
       01 EC-SCREEN-STARTING-COLUMN PIC 9(3) VALUE 44.
       01 EC-SCREEN-ITEM-TRUNCATED PIC 9(3) VALUE 45.
       01 EC-I-O-LINAGE PIC 9(3) VALUE 46.
       01 EC-REPORT-PAGE-LIMIT PIC 9(3) VALUE 47.
       01 EC-REPORT-LINE-OVERLAP PIC 9(3) VALUE 48.
       01 EC-SCREEN-LINE-NUMBER PIC 9(3) VALUE 49.
       01 EC-BOUND-ODO PIC 9(3) VALUE 50.
       01 EC-LOCALE-SIZE PIC 9(3) VALUE 51.
       01 EC-SORT-MERGE-RELEASE PIC 9(3) VALUE 52.
       01 EC-REPORT-SUM-SIZE PIC 9(3) VALUE 53.
       01 EC-REPORT-VARYING PIC 9(3) VALUE 54.
       01 EC-VALIDATE-VARYING PIC 9(3) VALUE 55.
       01 EC-USER PIC 9(3) VALUE 56.
       01 EC-MCS-NORMAL-TERMINATION PIC 9(3) VALUE 57.
       01 EC-MCS-ABNORMAL-TERMINATION PIC 9(3) VALUE 58.
       01 EC-ARGUMENT PIC 9(3) VALUE 59.
       01 EC-BOUND PIC 9(3) VALUE 60.
       01 EC-DATA PIC 9(3) VALUE 61.
       01 EC-EXTERNAL PIC 9(3) VALUE 62.
       01 EC-FLOW PIC 9(3) VALUE 63.
       01 EC-FUNCTION PIC 9(3) VALUE 64.
       01 EC-IMP PIC 9(3) VALUE 65.
       01 EC-LOCALE PIC 9(3) VALUE 66.
       01 EC-MCS PIC 9(3) VALUE 67.
       01 EC-OO PIC 9(3) VALUE 68.
       01 EC-ORDER PIC 9(3) VALUE 69.
       01 EC-OVERFLOW PIC 9(3) VALUE 70.
       01 EC-RANGE PIC 9(3) VALUE 71.
       01 EC-RAISING PIC 9(3) VALUE 72.
       01 EC-REPORT PIC 9(3) VALUE 73.
       01 EC-SCREEN PIC 9(3) VALUE 74.
       01 EC-SIZE PIC 9(3) VALUE 75.
       01 EC-SORT-MERGE PIC 9(3) VALUE 76.
       01 EC-STORAGE PIC 9(3) VALUE 77.
       01 EC-VALIDATE PIC 9(3) VALUE 78.
       01 EC-FLOW-GLOBAL-EXIT PIC 9(3) VALUE 79.
       01 EC-FLOW-GLOBAL-GOBACK PIC 9(3) VALUE 80.
       01 EC-OO-EXCEPTION PIC 9(3) VALUE 81.
       01 EC-ARGUMENT-FUNCTION PIC 9(3) VALUE 82.
       01 EC-ARGUMENT-IMP PIC 9(3) VALUE 83.
       01 EC-BOUND-FUNC-RET-VALUE PIC 9(3) VALUE 84.
       01 EC-BOUND-IMP PIC 9(3) VALUE 85.
       01 EC-BOUND-SET PIC 9(3) VALUE 86.
       01 EC-CONTINUE PIC 9(3) VALUE 87.
       01 EC-CONTINUE-IMP PIC 9(3) VALUE 88.
       01 EC-CONTINUE-LESS-THAN-ZERO PIC 9(3) VALUE 89.
       01 EC-DATA-CONVERSION PIC 9(3) VALUE 90.
       01 EC-DATA-IMP PIC 9(3) VALUE 91.
       01 EC-DATA-NOT-FINITE PIC 9(3) VALUE 92.
       01 EC-DATA-OVERFLOW PIC 9(3) VALUE 93.
       01 EC-EXTERNAL-DATA-MISMATCH PIC 9(3) VALUE 94.
       01 EC-EXTERNAL-FILE-MISMATCH PIC 9(3) VALUE 95.
       01 EC-EXTERNAL-FORMAT-CONFLICT PIC 9(3) VALUE 96.
       01 EC-EXTERNAL-IMP PIC 9(3) VALUE 97.
       01 EC-FLOW-IMP PIC 9(3) VALUE 98.
       01 EC-FLOW-RELEASE PIC 9(3) VALUE 99.
       01 EC-FLOW-REPORT PIC 9(3) VALUE 100.
       01 EC-FLOW-RETURN PIC 9(3) VALUE 101.
       01 EC-FLOW-SEARCH PIC 9(3) VALUE 102.
       01 EC-FLOW-USE PIC 9(3) VALUE 103.
       01 EC-FUNCTION-IMP PIC 9(3) VALUE 104.
       01 EC-FUNCTION-PTR-INVALID PIC 9(3) VALUE 105.
       01 EC-I-O-EOP PIC 9(3) VALUE 106.
       01 EC-I-O-EOP-OVERFLOW PIC 9(3) VALUE 107.
       01 EC-LOCALE-IMP PIC 9(3) VALUE 108.
       01 EC-LOCALE-INVALID-PTR PIC 9(3) VALUE 109.
       01 EC-MCS-IMP PIC 9(3) VALUE 110.
       01 EC-MCS-INVALID-TAG PIC 9(3) VALUE 111.
       01 EC-MCS-MESSAGE-LENGTH PIC 9(3) VALUE 112.
       01 EC-MCS-NO-REQUESTER PIC 9(3) VALUE 113.
       01 EC-MCS-NO-SERVER PIC 9(3) VALUE 114.
       01 EC-MCS-REQUESTOR-FAILED PIC 9(3) VALUE 115.
       01 EC-OO-ARG-OMITTED PIC 9(3) VALUE 116.
       01 EC-OO-IMP PIC 9(3) VALUE 117.
       01 EC-OO-NULL PIC 9(3) VALUE 118.
       01 EC-OO-RESOURCE PIC 9(3) VALUE 119.
       01 EC-OO-UNIVERSAL PIC 9(3) VALUE 120.
       01 EC-ORDER-IMP PIC 9(3) VALUE 121.
       01 EC-ORDER-NOT-SUPPORTED PIC 9(3) VALUE 122.
       01 EC-OVERFLOW-IMP PIC 9(3) VALUE 123.
       01 EC-OVERFLOW-STRING PIC 9(3) VALUE 124.
       01 EC-OVERFLOW-UNSTRING PIC 9(3) VALUE 125.
       01 EC-PROGRAM-ARG-MISMATCH PIC 9(3) VALUE 126.
       01 EC-PROGRAM-CANCEL-ACTIVE PIC 9(3) VALUE 127.
       01 EC-PROGRAM-IMP PIC 9(3) VALUE 128.
       01 EC-PROGRAM-PTR-NULL PIC 9(3) VALUE 129.
       01 EC-PROGRAM-RECURSIVE-CALL PIC 9(3) VALUE 130.
       01 EC-RAISING-IMP PIC 9(3) VALUE 131.
       01 EC-RAISING-NOT-SPECIFIED PIC 9(3) VALUE 132.
       01 EC-RANGE-IMP PIC 9(3) VALUE 133.
       01 EC-RANGE-INSPECT-SIZE PIC 9(3) VALUE 134.
       01 EC-RANGE-INVALID PIC 9(3) VALUE 135.
       01 EC-RANGE-PERFORM-VARYING PIC 9(3) VALUE 136.
       01 EC-RANGE-PTR PIC 9(3) VALUE 137.
       01 EC-RANGE-SEARCH-INDEX PIC 9(3) VALUE 138.
       01 EC-RANGE-SEARCH-NO-MATCH PIC 9(3) VALUE 139.
       01 EC-REPORT-ACTIVE PIC 9(3) VALUE 140.
       01 EC-REPORT-FILE-MODE PIC 9(3) VALUE 141.
       01 EC-REPORT-IMP PIC 9(3) VALUE 142.
       01 EC-REPORT-INACTIVE PIC 9(3) VALUE 143.
       01 EC-REPORT-NOT-TERMINATED PIC 9(3) VALUE 144.
       01 EC-SCREEN-FIELD-OVERLAP PIC 9(3) VALUE 145.
       01 EC-SCREEN-IMP PIC 9(3) VALUE 146.
       01 EC-SIZE-ADDRESS PIC 9(3) VALUE 147.
       01 EC-SIZE-IMP PIC 9(3) VALUE 148.
       01 EC-SIZE-ZERO-DIVIDE PIC 9(3) VALUE 149.
       01 EC-SORT-MERGE-ACTIVE PIC 9(3) VALUE 150.
       01 EC-SORT-MERGE-FILE-OPEN PIC 9(3) VALUE 151.
       01 EC-SORT-MERGE-IMP PIC 9(3) VALUE 152.
       01 EC-SORT-MERGE-RETURN PIC 9(3) VALUE 153.
       01 EC-SORT-MERGE-SEQUENCE PIC 9(3) VALUE 154.
       01 EC-STORAGE-IMP PIC 9(3) VALUE 155.
       01 EC-STORAGE-NOT-ALLOC PIC 9(3) VALUE 156.
       01 EC-VALIDATE-CONTENT PIC 9(3) VALUE 157.
       01 EC-VALIDATE-FORMAT PIC 9(3) VALUE 158.
       01 EC-VALIDATE-IMP PIC 9(3) VALUE 159.
       01 EC-VALIDATE-RELATION PIC 9(3) VALUE 160.
       01 EC-MCS-NO-RECEIVER PIC 9(3) VALUE 161.
       01 EC-SORT-MERGE-FILE-ACTIVE PIC 9(3) VALUE 162.
       01 EC-USER-FATAL-ERROR PIC 9(3) VALUE 163.
       01 EC-USER-OVERDRAWN PIC 9(3) VALUE 164.
       01 EC-MCS-NO-REQUESTOR PIC 9(3) VALUE 165.
       01 EC-IO-RECORD-CONTENT PIC 9(3) VALUE 166.
       PROCEDURE DIVISION.
       MAIN-P.
           IF EC-I-O-WARNING = 1
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-WARNING"
           END-IF.
           IF EC-PROGRAM-EXCEPTIONS = 2
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-EXCEPTIONS"
           END-IF.
           IF EC-ALL = 3
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ALL"
           END-IF.
           IF EC-PROGRAM = 4
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM"
           END-IF.
           IF EC-PROGRAM-ARG-OMITTED = 5
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-ARG-OMITTED"
           END-IF.
           IF EC-PROGRAM-NOT-FOUND = 6
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-NOT-FOUND"
           END-IF.
           IF EC-RANGE-INDEX = 7
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-INDEX"
           END-IF.
           IF EC-BOUND-REF-MOD = 8
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-REF-MOD"
           END-IF.
           IF EC-I-O = 9
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O"
           END-IF.
           IF EC-LOCALE-MISSING = 10
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-MISSING"
           END-IF.
           IF EC-LOCALE-INVALID = 11
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-INVALID"
           END-IF.
           IF EC-BOUND-SUBSCRIPT = 12
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-SUBSCRIPT"
           END-IF.
           IF EC-FUNCTION-NOT-FOUND = 13
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION-NOT-FOUND"
           END-IF.
           IF EC-PROGRAM-RESOURCES = 14
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-RESOURCES"
           END-IF.
           IF EC-FUNCTION-PTR-NULL = 15
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION-PTR-NULL"
           END-IF.
           IF EC-FUNCTION-ARG-OMITTED = 16
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION-ARG-OMITTED"
           END-IF.
           IF EC-OO-CONFORMANCE = 17
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-CONFORMANCE"
           END-IF.
           IF EC-BOUND-OVERFLOW = 18
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-OVERFLOW"
           END-IF.
           IF EC-BOUND-TABLE-LIMIT = 19
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-TABLE-LIMIT"
           END-IF.
           IF EC-STORAGE-NOT-AVAIL = 20
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-STORAGE-NOT-AVAIL"
           END-IF.
           IF EC-SIZE-EXPONENTIATION = 21
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-EXPONENTIATION"
           END-IF.
           IF EC-DATA-INCOMPATIBLE = 22
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-INCOMPATIBLE"
           END-IF.
           IF EC-SIZE-OVERFLOW = 23
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-OVERFLOW"
           END-IF.
           IF EC-SIZE-UNDERFLOW = 24
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-UNDERFLOW"
           END-IF.
           IF EC-LOCALE-INCOMPATIBLE = 25
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-INCOMPATIBLE"
           END-IF.
           IF EC-I-O-AT-END = 26
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-AT-END"
           END-IF.
           IF EC-I-O-INVALID-KEY = 27
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-INVALID-KEY"
           END-IF.
           IF EC-I-O-PERMANENT-ERROR = 28
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-PERMANENT-ERROR"
           END-IF.
           IF EC-I-O-LOGIC-ERROR = 29
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-LOGIC-ERROR"
           END-IF.
           IF EC-I-O-RECORD-OPERATION = 30
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-RECORD-OPERATION"
           END-IF.
           IF EC-I-O-FILE-SHARING = 31
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-FILE-SHARING"
           END-IF.
           IF EC-I-O-RECORD-CONTENT = 32
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-RECORD-CONTENT"
           END-IF.
           IF EC-I-O-IMP = 33
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-IMP"
           END-IF.
           IF EC-FLOW-APPLY = 34
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-APPLY"
           END-IF.
           IF EC-FLOW-COMMIT = 35
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-COMMIT"
           END-IF.
           IF EC-FLOW-ROLLBACK = 36
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-ROLLBACK"
           END-IF.
           IF EC-OO-METHOD = 37
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-METHOD"
           END-IF.
           IF EC-SIZE-TRUNCATION = 38
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-TRUNCATION"
           END-IF.
           IF EC-FLOW-APPLY-COMMIT = 39
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-APPLY-COMMIT"
           END-IF.
           IF EC-DATA-PTR-NULL = 40
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-PTR-NULL"
           END-IF.
           IF EC-BOUND-PTR = 41
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-PTR"
           END-IF.
           IF EC-REPORT-COLUMN-OVERLAP = 42
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-COLUMN-OVERLAP"
           END-IF.
           IF EC-REPORT-PAGE-WIDTH = 43
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-PAGE-WIDTH"
           END-IF.
           IF EC-SCREEN-STARTING-COLUMN = 44
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN-STARTING-COLUMN"
           END-IF.
           IF EC-SCREEN-ITEM-TRUNCATED = 45
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN-ITEM-TRUNCATED"
           END-IF.
           IF EC-I-O-LINAGE = 46
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-LINAGE"
           END-IF.
           IF EC-REPORT-PAGE-LIMIT = 47
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-PAGE-LIMIT"
           END-IF.
           IF EC-REPORT-LINE-OVERLAP = 48
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-LINE-OVERLAP"
           END-IF.
           IF EC-SCREEN-LINE-NUMBER = 49
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN-LINE-NUMBER"
           END-IF.
           IF EC-BOUND-ODO = 50
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-ODO"
           END-IF.
           IF EC-LOCALE-SIZE = 51
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-SIZE"
           END-IF.
           IF EC-SORT-MERGE-RELEASE = 52
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-RELEASE"
           END-IF.
           IF EC-REPORT-SUM-SIZE = 53
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-SUM-SIZE"
           END-IF.
           IF EC-REPORT-VARYING = 54
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-VARYING"
           END-IF.
           IF EC-VALIDATE-VARYING = 55
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE-VARYING"
           END-IF.
           IF EC-USER = 56
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-USER"
           END-IF.
           IF EC-MCS-NORMAL-TERMINATION = 57
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-NORMAL-TERMINATION"
           END-IF.
           IF EC-MCS-ABNORMAL-TERMINATION = 58
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-ABNORMAL-TERMINATION"
           END-IF.
           IF EC-ARGUMENT = 59
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ARGUMENT"
           END-IF.
           IF EC-BOUND = 60
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND"
           END-IF.
           IF EC-DATA = 61
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA"
           END-IF.
           IF EC-EXTERNAL = 62
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-EXTERNAL"
           END-IF.
           IF EC-FLOW = 63
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW"
           END-IF.
           IF EC-FUNCTION = 64
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION"
           END-IF.
           IF EC-IMP = 65
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-IMP"
           END-IF.
           IF EC-LOCALE = 66
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE"
           END-IF.
           IF EC-MCS = 67
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS"
           END-IF.
           IF EC-OO = 68
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO"
           END-IF.
           IF EC-ORDER = 69
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ORDER"
           END-IF.
           IF EC-OVERFLOW = 70
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OVERFLOW"
           END-IF.
           IF EC-RANGE = 71
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE"
           END-IF.
           IF EC-RAISING = 72
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RAISING"
           END-IF.
           IF EC-REPORT = 73
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT"
           END-IF.
           IF EC-SCREEN = 74
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN"
           END-IF.
           IF EC-SIZE = 75
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE"
           END-IF.
           IF EC-SORT-MERGE = 76
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE"
           END-IF.
           IF EC-STORAGE = 77
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-STORAGE"
           END-IF.
           IF EC-VALIDATE = 78
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE"
           END-IF.
           IF EC-FLOW-GLOBAL-EXIT = 79
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-GLOBAL-EXIT"
           END-IF.
           IF EC-FLOW-GLOBAL-GOBACK = 80
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-GLOBAL-GOBACK"
           END-IF.
           IF EC-OO-EXCEPTION = 81
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-EXCEPTION"
           END-IF.
           IF EC-ARGUMENT-FUNCTION = 82
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ARGUMENT-FUNCTION"
           END-IF.
           IF EC-ARGUMENT-IMP = 83
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ARGUMENT-IMP"
           END-IF.
           IF EC-BOUND-FUNC-RET-VALUE = 84
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-FUNC-RET-VALUE"
           END-IF.
           IF EC-BOUND-IMP = 85
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-IMP"
           END-IF.
           IF EC-BOUND-SET = 86
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-BOUND-SET"
           END-IF.
           IF EC-CONTINUE = 87
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-CONTINUE"
           END-IF.
           IF EC-CONTINUE-IMP = 88
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-CONTINUE-IMP"
           END-IF.
           IF EC-CONTINUE-LESS-THAN-ZERO = 89
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-CONTINUE-LESS-THAN-ZERO"
           END-IF.
           IF EC-DATA-CONVERSION = 90
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-CONVERSION"
           END-IF.
           IF EC-DATA-IMP = 91
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-IMP"
           END-IF.
           IF EC-DATA-NOT-FINITE = 92
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-NOT-FINITE"
           END-IF.
           IF EC-DATA-OVERFLOW = 93
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-DATA-OVERFLOW"
           END-IF.
           IF EC-EXTERNAL-DATA-MISMATCH = 94
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-EXTERNAL-DATA-MISMATCH"
           END-IF.
           IF EC-EXTERNAL-FILE-MISMATCH = 95
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-EXTERNAL-FILE-MISMATCH"
           END-IF.
           IF EC-EXTERNAL-FORMAT-CONFLICT = 96
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-EXTERNAL-FORMAT-CONFLICT"
           END-IF.
           IF EC-EXTERNAL-IMP = 97
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-EXTERNAL-IMP"
           END-IF.
           IF EC-FLOW-IMP = 98
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-IMP"
           END-IF.
           IF EC-FLOW-RELEASE = 99
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-RELEASE"
           END-IF.
           IF EC-FLOW-REPORT = 100
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-REPORT"
           END-IF.
           IF EC-FLOW-RETURN = 101
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-RETURN"
           END-IF.
           IF EC-FLOW-SEARCH = 102
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-SEARCH"
           END-IF.
           IF EC-FLOW-USE = 103
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FLOW-USE"
           END-IF.
           IF EC-FUNCTION-IMP = 104
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION-IMP"
           END-IF.
           IF EC-FUNCTION-PTR-INVALID = 105
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-FUNCTION-PTR-INVALID"
           END-IF.
           IF EC-I-O-EOP = 106
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-EOP"
           END-IF.
           IF EC-I-O-EOP-OVERFLOW = 107
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-I-O-EOP-OVERFLOW"
           END-IF.
           IF EC-LOCALE-IMP = 108
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-IMP"
           END-IF.
           IF EC-LOCALE-INVALID-PTR = 109
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-LOCALE-INVALID-PTR"
           END-IF.
           IF EC-MCS-IMP = 110
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-IMP"
           END-IF.
           IF EC-MCS-INVALID-TAG = 111
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-INVALID-TAG"
           END-IF.
           IF EC-MCS-MESSAGE-LENGTH = 112
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-MESSAGE-LENGTH"
           END-IF.
           IF EC-MCS-NO-REQUESTER = 113
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-NO-REQUESTER"
           END-IF.
           IF EC-MCS-NO-SERVER = 114
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-NO-SERVER"
           END-IF.
           IF EC-MCS-REQUESTOR-FAILED = 115
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-REQUESTOR-FAILED"
           END-IF.
           IF EC-OO-ARG-OMITTED = 116
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-ARG-OMITTED"
           END-IF.
           IF EC-OO-IMP = 117
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-IMP"
           END-IF.
           IF EC-OO-NULL = 118
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-NULL"
           END-IF.
           IF EC-OO-RESOURCE = 119
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-RESOURCE"
           END-IF.
           IF EC-OO-UNIVERSAL = 120
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OO-UNIVERSAL"
           END-IF.
           IF EC-ORDER-IMP = 121
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ORDER-IMP"
           END-IF.
           IF EC-ORDER-NOT-SUPPORTED = 122
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-ORDER-NOT-SUPPORTED"
           END-IF.
           IF EC-OVERFLOW-IMP = 123
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OVERFLOW-IMP"
           END-IF.
           IF EC-OVERFLOW-STRING = 124
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OVERFLOW-STRING"
           END-IF.
           IF EC-OVERFLOW-UNSTRING = 125
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-OVERFLOW-UNSTRING"
           END-IF.
           IF EC-PROGRAM-ARG-MISMATCH = 126
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-ARG-MISMATCH"
           END-IF.
           IF EC-PROGRAM-CANCEL-ACTIVE = 127
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-CANCEL-ACTIVE"
           END-IF.
           IF EC-PROGRAM-IMP = 128
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-IMP"
           END-IF.
           IF EC-PROGRAM-PTR-NULL = 129
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-PTR-NULL"
           END-IF.
           IF EC-PROGRAM-RECURSIVE-CALL = 130
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-PROGRAM-RECURSIVE-CALL"
           END-IF.
           IF EC-RAISING-IMP = 131
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RAISING-IMP"
           END-IF.
           IF EC-RAISING-NOT-SPECIFIED = 132
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RAISING-NOT-SPECIFIED"
           END-IF.
           IF EC-RANGE-IMP = 133
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-IMP"
           END-IF.
           IF EC-RANGE-INSPECT-SIZE = 134
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-INSPECT-SIZE"
           END-IF.
           IF EC-RANGE-INVALID = 135
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-INVALID"
           END-IF.
           IF EC-RANGE-PERFORM-VARYING = 136
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-PERFORM-VARYING"
           END-IF.
           IF EC-RANGE-PTR = 137
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-PTR"
           END-IF.
           IF EC-RANGE-SEARCH-INDEX = 138
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-SEARCH-INDEX"
           END-IF.
           IF EC-RANGE-SEARCH-NO-MATCH = 139
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-RANGE-SEARCH-NO-MATCH"
           END-IF.
           IF EC-REPORT-ACTIVE = 140
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-ACTIVE"
           END-IF.
           IF EC-REPORT-FILE-MODE = 141
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-FILE-MODE"
           END-IF.
           IF EC-REPORT-IMP = 142
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-IMP"
           END-IF.
           IF EC-REPORT-INACTIVE = 143
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-INACTIVE"
           END-IF.
           IF EC-REPORT-NOT-TERMINATED = 144
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-REPORT-NOT-TERMINATED"
           END-IF.
           IF EC-SCREEN-FIELD-OVERLAP = 145
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN-FIELD-OVERLAP"
           END-IF.
           IF EC-SCREEN-IMP = 146
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SCREEN-IMP"
           END-IF.
           IF EC-SIZE-ADDRESS = 147
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-ADDRESS"
           END-IF.
           IF EC-SIZE-IMP = 148
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-IMP"
           END-IF.
           IF EC-SIZE-ZERO-DIVIDE = 149
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SIZE-ZERO-DIVIDE"
           END-IF.
           IF EC-SORT-MERGE-ACTIVE = 150
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-ACTIVE"
           END-IF.
           IF EC-SORT-MERGE-FILE-OPEN = 151
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-FILE-OPEN"
           END-IF.
           IF EC-SORT-MERGE-IMP = 152
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-IMP"
           END-IF.
           IF EC-SORT-MERGE-RETURN = 153
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-RETURN"
           END-IF.
           IF EC-SORT-MERGE-SEQUENCE = 154
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-SEQUENCE"
           END-IF.
           IF EC-STORAGE-IMP = 155
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-STORAGE-IMP"
           END-IF.
           IF EC-STORAGE-NOT-ALLOC = 156
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-STORAGE-NOT-ALLOC"
           END-IF.
           IF EC-VALIDATE-CONTENT = 157
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE-CONTENT"
           END-IF.
           IF EC-VALIDATE-FORMAT = 158
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE-FORMAT"
           END-IF.
           IF EC-VALIDATE-IMP = 159
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE-IMP"
           END-IF.
           IF EC-VALIDATE-RELATION = 160
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-VALIDATE-RELATION"
           END-IF.
           IF EC-MCS-NO-RECEIVER = 161
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-NO-RECEIVER"
           END-IF.
           IF EC-SORT-MERGE-FILE-ACTIVE = 162
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-SORT-MERGE-FILE-ACTIVE"
           END-IF.
           IF EC-USER-FATAL-ERROR = 163
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-USER-FATAL-ERROR"
           END-IF.
           IF EC-USER-OVERDRAWN = 164
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-USER-OVERDRAWN"
           END-IF.
           IF EC-MCS-NO-REQUESTOR = 165
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-MCS-NO-REQUESTOR"
           END-IF.
           IF EC-IO-RECORD-CONTENT = 166
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EC-IO-RECORD-CONTENT"
           END-IF.
           MOVE SEEN-COUNT TO ED.
           DISPLAY "NAMES=" ED.
           STOP RUN.
