*>--- conformance-case
*> id: pb3338_apply_commit_sr7_object_reference
*> rules: [SR-12.4.6.3.3-7, SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr7_object_reference-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR7 - "APPLY COMMIT clauses shall not include data items containing
*> object-reference data items": WS-OBJ is an object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s7.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-OBJ. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
