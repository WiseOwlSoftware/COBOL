      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3212-external-fd-item-relative-key
      *> rules: [GR-13.18.22.4-4, GR-12.4.5.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3212 - ISO 2023 13.18.22.4 GR4 b): "If the EXTERNAL
      *> clause is specified in a file description entry ... b) the data
      *> contained in all record description entries" of that file is
      *> external, so RK, an item of the EXTERNAL file KEYS-FILE's
      *> record, is an external data item, and 14.8.4.2's "the file
      *> status, linage and relative key data items shall be external
      *> data items" admits it as the RELATIVE KEY of the EXTERNAL file
      *> REL-FILE (12.4.5.3 GR1 h).  Why each leg can fail: the
      *> corresponding-external-item identity asked only the record's own
      *> EXTERNAL clause and type, so the program was refused COBOL1624;
      *> a key read from other storage would fetch the wrong record or
      *> take INVALID KEY.  Expected: record 5 then record 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEYS-FILE ASSIGN TO "pb3212k.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "pb3212r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD KEYS-FILE IS EXTERNAL.
       01 KEYS-REC.
          05 RK PIC 9(4).
          05 FILLER PIC X(6).
       FD REL-FILE IS EXTERNAL.
       01 REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT REL-FILE
           MOVE 2 TO RK
           MOVE "SECOND" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE 2 INVALID".
           MOVE 5 TO RK
           MOVE "FIFTH" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE 5 INVALID".
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO RK
           READ REL-FILE INVALID KEY DISPLAY "READ 5 INVALID".
           DISPLAY REL-REC
           MOVE 2 TO RK
           READ REL-FILE INVALID KEY DISPLAY "READ 2 INVALID".
           DISPLAY REL-REC
           CLOSE REL-FILE
           EXIT PROGRAM.
       END PROGRAM PB3212A.
      *>--- test
      *> id: pb3212-external-fd-key-invalid-key
      *> rules: [GR-13.18.22.4-4, GR-12.4.5.3-1, GR-14.9.30.4-29]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3212 review R1-1 (c), the exception path of
      *> conformance:pb3212-external-fd-item-relative-key. RK is an
      *> item of the EXTERNAL file KEYS-FILE's record, so it is an
      *> external data item (ISO 2023 13.18.22.4 GR4 b) and may be the
      *> RELATIVE KEY of the EXTERNAL file REL-FILE (14.8.4.2; 12.4.5.3
      *> GR1 h); FS is an EXTERNAL working-storage item, since a FILE
      *> STATUS item is not in the file section (12.4.5.8.3 SR2).
      *> Only record 2 is written.
      *> 14.9.30.4 GR29: READ "sets the file position indicator to the
      *> value contained in the data item referenced by the RELATIVE
      *> KEY clause" and "If the physical file does not contain such
      *> a record, the invalid key condition exists"; 9.1.13.5 GR3 a):
      *> I-O status 23.  A key read from storage other than RK would
      *> fetch record 2 for key 3 or miss record 2.  Expected: record 3
      *> takes INVALID KEY with status 23, record 2 reads with 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEYS-FILE ASSIGN TO "pb3212ik.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "pb3212ir.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD KEYS-FILE IS EXTERNAL.
       01 KEYS-REC.
          05 RK PIC 9(4).
          05 FILLER PIC X(6).
       FD REL-FILE IS EXTERNAL.
       01 REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS IS EXTERNAL PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT REL-FILE
           MOVE 2 TO RK
           MOVE "SECOND" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE 2 INVALID".
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 3 TO RK
           READ REL-FILE
               INVALID KEY DISPLAY "READ 3 INVALID " FS
               NOT INVALID KEY DISPLAY "READ 3 FOUND " FS.
           MOVE 2 TO RK
           READ REL-FILE
               INVALID KEY DISPLAY "READ 2 INVALID " FS
               NOT INVALID KEY DISPLAY "READ 2 " REL-REC " " FS.
           CLOSE REL-FILE
           EXIT PROGRAM.
       END PROGRAM PB3212I.
      *>--- test
      *> id: pb231-external-pointer-item
      *> rules: [SR-13.18.22.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.22.3 SR4: "The EXTERNAL clause shall not be
      *> specified for a data item of class object or pointer."
      *> kb/Work PB231 (the pointer third): this shape USED to be
      *> rejected - by COBOL1695's EXTERNAL twin, i.e. "recognized
      *> but not yet implemented", which is a different verdict about a
      *> different thing. Opening the byte-window carriage gate to
      *> pointer-class leaves would have made a NONCONFORMING program
      *> compile clean: an under-rejection created by a fix. So the rule
      *> that actually bars it is screened in the same change set, and
      *> this fixture is what keeps it screened.
      *> THE RULE NAMES THE ITEM'S OWN CLASS. 13.18.60.4 GR23 makes a
      *> USAGE POINTER entry "a data-pointer data item", and 8.5.2 puts
      *> it in class pointer - so EP is barred. A strongly-typed
      *> EXTERNAL group holding a pointer MEMBER is class <type-name>,
      *> not pointer (8.5.2.1), so SR4 does not bar it (13.18.22.3 SR5
      *> asks only that its type declaration also be external); that
      *> legal shape runs in the positive corpus, so this fixture cannot
      *> be satisfied by refusing pointers under EXTERNAL wholesale.
      *> The EXTERNAL clause is a COBOL-85 element, but USAGE POINTER
      *> is a COBOL-2002 introduction, so at --std 85 the program draws
      *> the edition gate (COBOL0900) instead and the reject-at list
      *> names the three editions where SR4 is the reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231EXTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EP USAGE POINTER EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
