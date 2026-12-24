      *>--- conformance-case
      *> id: suite14_exception_names_of_2023_as_variables
      *> rules: [2014-SR-8.12-p2]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.12: the exception-names are compiler-directive words,
      *> so none may be a compilation-variable-name. Only the
      *> exception-names of §2014:14.6.12.1.5 are meant; a name that
      *> only the 2023 text has is an ordinary word at 2014.
      *> The names are those of the 2023 text that have the form of an
      *> exception-name and are not in the 2014 text. Control of
      *> suite14-exception-name-as-variable.
       >>DEFINE ANOTHER-NAME AS 1
       >>DEFINE EC-BOUND-FUNC-RET-VALUE AS 1
       >>DEFINE EC-CONTINUE AS 2
       >>DEFINE EC-CONTINUE-IMP AS 3
       >>DEFINE EC-CONTINUE-LESS-THAN-ZERO AS 4
       >>DEFINE EC-EXTERNAL AS 5
       >>DEFINE EC-EXTERNAL-DATA-MISMATCH AS 6
       >>DEFINE EC-EXTERNAL-FILE-MISMATCH AS 7
       >>DEFINE EC-EXTERNAL-FORMAT-CONFLICT AS 8
       >>DEFINE EC-EXTERNAL-IMP AS 9
       >>DEFINE EC-FLOW-APPLY AS 10
       >>DEFINE EC-FLOW-APPLY-COMMIT AS 11
       >>DEFINE EC-FLOW-COMMIT AS 12
       >>DEFINE EC-FLOW-ROLLBACK AS 13
       >>DEFINE EC-FUNCTION-IMP AS 14
       >>DEFINE EC-I-O-RECORD-CONTENT AS 15
       >>DEFINE EC-I-O-WARNING AS 16
       >>DEFINE EC-IO-RECORD-CONTENT AS 17
       >>DEFINE EC-MCS AS 18
       >>DEFINE EC-MCS-ABNORMAL-TERMINATION AS 19
       >>DEFINE EC-MCS-IMP AS 20
       >>DEFINE EC-MCS-INVALID-TAG AS 21
       >>DEFINE EC-MCS-MESSAGE-LENGTH AS 22
       >>DEFINE EC-MCS-NO-RECEIVER AS 23
       >>DEFINE EC-MCS-NO-REQUESTER AS 24
       >>DEFINE EC-MCS-NO-REQUESTOR AS 25
       >>DEFINE EC-MCS-NO-SERVER AS 26
       >>DEFINE EC-MCS-NORMAL-TERMINATION AS 27
       >>DEFINE EC-MCS-REQUESTOR-FAILED AS 28
       >>DEFINE EC-SORT-MERGE-FILE-ACTIVE AS 29
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1DDB87E.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF EC-BOUND-FUNC-RET-VALUE = 1
           DISPLAY "EC-BOUND-FUNC-RET-VALUE"
       >>END-IF
       >>IF EC-CONTINUE = 2
           DISPLAY "EC-CONTINUE"
       >>END-IF
       >>IF EC-CONTINUE-IMP = 3
           DISPLAY "EC-CONTINUE-IMP"
       >>END-IF
       >>IF EC-CONTINUE-LESS-THAN-ZERO = 4
           DISPLAY "EC-CONTINUE-LESS-THAN-ZERO"
       >>END-IF
       >>IF EC-EXTERNAL = 5
           DISPLAY "EC-EXTERNAL"
       >>END-IF
       >>IF EC-EXTERNAL-DATA-MISMATCH = 6
           DISPLAY "EC-EXTERNAL-DATA-MISMATCH"
       >>END-IF
       >>IF EC-EXTERNAL-FILE-MISMATCH = 7
           DISPLAY "EC-EXTERNAL-FILE-MISMATCH"
       >>END-IF
       >>IF EC-EXTERNAL-FORMAT-CONFLICT = 8
           DISPLAY "EC-EXTERNAL-FORMAT-CONFLICT"
       >>END-IF
       >>IF EC-EXTERNAL-IMP = 9
           DISPLAY "EC-EXTERNAL-IMP"
       >>END-IF
       >>IF EC-FLOW-APPLY = 10
           DISPLAY "EC-FLOW-APPLY"
       >>END-IF
       >>IF EC-FLOW-APPLY-COMMIT = 11
           DISPLAY "EC-FLOW-APPLY-COMMIT"
       >>END-IF
       >>IF EC-FLOW-COMMIT = 12
           DISPLAY "EC-FLOW-COMMIT"
       >>END-IF
       >>IF EC-FLOW-ROLLBACK = 13
           DISPLAY "EC-FLOW-ROLLBACK"
       >>END-IF
       >>IF EC-FUNCTION-IMP = 14
           DISPLAY "EC-FUNCTION-IMP"
       >>END-IF
       >>IF EC-I-O-RECORD-CONTENT = 15
           DISPLAY "EC-I-O-RECORD-CONTENT"
       >>END-IF
       >>IF EC-I-O-WARNING = 16
           DISPLAY "EC-I-O-WARNING"
       >>END-IF
       >>IF EC-IO-RECORD-CONTENT = 17
           DISPLAY "EC-IO-RECORD-CONTENT"
       >>END-IF
       >>IF EC-MCS = 18
           DISPLAY "EC-MCS"
       >>END-IF
       >>IF EC-MCS-ABNORMAL-TERMINATION = 19
           DISPLAY "EC-MCS-ABNORMAL-TERMINATION"
       >>END-IF
       >>IF EC-MCS-IMP = 20
           DISPLAY "EC-MCS-IMP"
       >>END-IF
       >>IF EC-MCS-INVALID-TAG = 21
           DISPLAY "EC-MCS-INVALID-TAG"
       >>END-IF
       >>IF EC-MCS-MESSAGE-LENGTH = 22
           DISPLAY "EC-MCS-MESSAGE-LENGTH"
       >>END-IF
       >>IF EC-MCS-NO-RECEIVER = 23
           DISPLAY "EC-MCS-NO-RECEIVER"
       >>END-IF
       >>IF EC-MCS-NO-REQUESTER = 24
           DISPLAY "EC-MCS-NO-REQUESTER"
       >>END-IF
       >>IF EC-MCS-NO-REQUESTOR = 25
           DISPLAY "EC-MCS-NO-REQUESTOR"
       >>END-IF
       >>IF EC-MCS-NO-SERVER = 26
           DISPLAY "EC-MCS-NO-SERVER"
       >>END-IF
       >>IF EC-MCS-NORMAL-TERMINATION = 27
           DISPLAY "EC-MCS-NORMAL-TERMINATION"
       >>END-IF
       >>IF EC-MCS-REQUESTOR-FAILED = 28
           DISPLAY "EC-MCS-REQUESTOR-FAILED"
       >>END-IF
       >>IF EC-SORT-MERGE-FILE-ACTIVE = 29
           DISPLAY "EC-SORT-MERGE-FILE-ACTIVE"
       >>END-IF
           STOP RUN.
