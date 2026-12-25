*>--- conformance-case
*> id: pb1193-rewrite-global-record-local-fd
*> rules: [SR-13.18.27.3-3, 2014-SR-13.18.27.2-3,
*>    2002-SR-13.16.25.2-3, SR-14.9.35.3-3, 2014-SR-14.9.33.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: rewrite_of_a_record_of_a_global_file_from_a_contained_program
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
      *> kb/Work PB1193 - the REWRITE twin of pb1193-write-global-record-
      *> local-fd: a contained program REWRITEs a record that is a global
      *> name through its OWN GLOBAL clause (13.18.27.3 SR1 b) while its
      *> file description entry has no GLOBAL clause.
      *> RULE (14.9.35.3 SR3): "If record-name-1 is defined in a
      *> containing program and is referenced in a contained program,
      *> the file description entry for the file associated with
      *> record-name-1 shall contain a GLOBAL clause."
      *> cite.py --check 14.9.35.3 "If record-name-1 is defined in a
      *>   containing program and is referenced in a contained program,
      *>   the file description entry for the file associated with
      *>   record-name-1 shall contain a GLOBAL clause." -> OK 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1193N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "OUTER" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           CALL "PB1193N2C"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2C.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           REWRITE R1 *> <<
           EXIT PROGRAM.
       END PROGRAM PB1193N2C.
       END PROGRAM PB1193N2.
