      *>--- conformance-case
      *> id: pb7911_key_outside_locale_sequence
      *> rules: [GR-9.1.13.11-1, GR-12.4.5.7.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.11 (§2002:8.8.4.1.1.8.2, the same words): "If
      *> the locale does not define a collating sequence for all
      *> characters of the operands, the EC-LOCALE-INCOMPATIBLE
      *> exception condition is set to exist". A record key is compared
      *> by the rules for a relation condition (§2023:12.4.5.12.4 GR1),
      *> and the I-O status is set "prior to the execution of any
      *> applicable exception processing statements" (§2023:9.1.13.1).
      *> The status is implementor-defined, 9A (docs/conformance/7/
      *> DOC-A.1-110.md): each statement whose own key holds an
      *> unpaired surrogate is unsuccessful, the declarative sees 9A
      *> and not the ?? stored before it, the file is unchanged, and
      *> the connector stays usable: the last READ finds the one record
      *> written. With the checking off the statements are successful
      *> (the engine orders every code unit); the WRITE duplicates the
      *> alternate key of the record just read, 02.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7911A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET GE FOR NATIONAL IS LOCALE GER
           LOCALE GER IS "de-DE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "PB7911A"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IX-K
               ALTERNATE RECORD KEY IS IX-A WITH DUPLICATES
               COLLATING SEQUENCE OF IX-K IS GE
               COLLATING SEQUENCE OF IX-A IS GE
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IXR.
          02 IX-K PIC N(2).
          02 IX-A PIC N(2).
          02 IX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INCOMPATIBLE.
       H-P.
           DISPLAY "  HANDLED " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IX
           MOVE N"bb" TO IX-K
           MOVE N"cc" TO IX-A
           MOVE "1" TO IX-D
           WRITE IXR
           DISPLAY "GOOD WRITE " FS
           DISPLAY "WRITE, PRIME KEY"
           MOVE NX"D8000061" TO IX-K
           MOVE "??" TO FS
           WRITE IXR
           DISPLAY "  AFTER " FS
           DISPLAY "WRITE, ALTERNATE KEY"
           MOVE N"dd" TO IX-K
           MOVE NX"D8000061" TO IX-A
           MOVE "??" TO FS
           WRITE IXR
           DISPLAY "  AFTER " FS
           CLOSE IX
           OPEN I-O IX
           MOVE NX"D8000061" TO IX-K
           DISPLAY "READ"
           MOVE "??" TO FS
           READ IX KEY IS IX-K
               INVALID KEY DISPLAY "  INVALID KEY"
               NOT INVALID KEY DISPLAY "  FOUND"
           END-READ
           DISPLAY "  AFTER " FS
           DISPLAY "START"
           MOVE "??" TO FS
           START IX KEY IS NOT LESS THAN IX-K
               INVALID KEY DISPLAY "  INVALID KEY"
               NOT INVALID KEY DISPLAY "  POSITIONED"
           END-START
           DISPLAY "  AFTER " FS
           DISPLAY "REWRITE"
           MOVE "??" TO FS
           REWRITE IXR
               INVALID KEY DISPLAY "  INVALID KEY"
               NOT INVALID KEY DISPLAY "  REPLACED"
           END-REWRITE
           DISPLAY "  AFTER " FS
           DISPLAY "DELETE"
           MOVE "??" TO FS
           DELETE IX
               INVALID KEY DISPLAY "  INVALID KEY"
               NOT INVALID KEY DISPLAY "  REMOVED"
           END-DELETE
           DISPLAY "  AFTER " FS
           DISPLAY "REWRITE, ALTERNATE KEY"
           MOVE N"bb" TO IX-K
           MOVE NX"D8000061" TO IX-A
           MOVE "2" TO IX-D
           MOVE "??" TO FS
           REWRITE IXR
           DISPLAY "  AFTER " FS
           READ IX KEY IS IX-K
               INVALID KEY DISPLAY "LOST"
               NOT INVALID KEY DISPLAY "KEPT " IX-D FS
           END-READ
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING OFF
           MOVE NX"D8000061" TO IX-K
           MOVE "3" TO IX-D
           WRITE IXR
           DISPLAY "UNCHECKED WRITE " FS
           READ IX KEY IS IX-K
               INVALID KEY DISPLAY "LOST"
               NOT INVALID KEY DISPLAY "FOUND " IX-D FS
           END-READ
           CLOSE IX
           DISPLAY "END"
           STOP RUN.
