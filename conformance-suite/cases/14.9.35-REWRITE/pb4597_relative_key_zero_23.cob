      *>--- conformance-case
      *> id: pb4597_relative_key_zero_23
      *> rules: [GR-12.4.5.13.4-1, GR-14.9.35.4-21, GR-14.9.10.4-4,
      *>    GR-9.1.13.5-3, 2014-GR-12.4.4.12.3-1, 2014-GR-14.9.9.3-4,
      *>    2014-GR-9.1.12.4-3, 2014-GR-14.9.33.3-20, GR-12.4.5.10.3-4,
      *>    2014-GR-12.4.4.9.2-3, 2002-GR-12.3.4.9.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB4597, PB4613. Fails on the fault that record is of:
      *> RELATIVE file: random or dynamic DELETE and REWRITE with
      *> relative key 0 return status 24 instead of 23 (READ of the same
      *> key gives 23).
      *> §2023:12.4.5.13.4 1): "The first logical record has a relative
      *> record number of 1". No record can exist at relative record
      *> number 0.
      *> §2023:14.9.35.4 21), REWRITE of a relative file in random or
      *> dynamic access: "If the file does not contain the record
      *> specified by the key, the invalid key condition exists. When
      *> the invalid key condition is recognized, the execution of the
      *> REWRITE statement is unsuccessful and the I-O status in the
      *> rewrite file connector is set to the invalid key condition
      *> '23'." The rule names the value itself, and no REWRITE general
      *> rule (1 to 25), in either file organization, gives 24. A
      *> spec-wide search shows every '24' is 9.1.13.5 4), WRITE 29 a),
      *> 33 b) and c), 42 d), or A.1 107). (§2023:14.9.35.4 14) lists
      *> "General rules 2, 5, 11, 16, 17, 20, 21, 22, 23, and 25" for a
      *> failed REWRITE, a list that names rule 2, which sets no status,
      *> and omits rule 3, which sets '49'; it is not relied on here.)
      *> §2023:14.9.10.4 4), DELETE of a relative file in random or
      *> dynamic access, "logically removes from the physical file that
      *> record identified by the content of the relative key data
      *> item", and "If the physical file does not contain the record
      *> specified by the key, the invalid key condition exists."
      *> §2023:9.1.14 1) sets the status "to a value indicating the
      *> invalid key condition as described in 9.1.13.5".
      *> §2023:9.1.13.5 3) a) gives 23 when "an attempt is made to
      *> randomly access a record that does not exist in the physical
      *> file". That is this case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4597FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "key0.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(2).
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "R001" TO REC
           WRITE REC
           CLOSE F
           OPEN I-O F
           MOVE 0 TO RK
           READ F
           DISPLAY "READ 0    " FS
           MOVE 0 TO RK
           MOVE "XXXX" TO REC
           REWRITE REC
           DISPLAY "REWRITE 0 " FS
           MOVE 0 TO RK
           DELETE F RECORD
           DISPLAY "DELETE 0  " FS
           MOVE 1 TO RK
           READ F
           DISPLAY "READ 1    " FS " " REC
           CLOSE F
           STOP RUN.
