      *>--- conformance-case
      *> id: pb6842_synchronized_items_keep_their_values_85
      *> rules: [1985-FMT-VI.5.13.2, 1985-GR-VI.5.13.4-1, 1985-GR-VI.5.13.4-2, 1985-GR-VI.5.13.4-8]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6842, the portable witness of g85_f09_02. §1985:VI.5.13.2: the format {SYNCHRONIZED | SYNC}
      *> [LEFT | RIGHT]; §1985:VI.5.13.3 SR2 (cite.py OK): "SYNC is an abbreviation for SYNCHRONIZED". GN is
      *> SYNCHRONIZED, FL SYNCHRONIZED LEFT, FR SYNC RIGHT, SN SYNC: the four forms are written and accepted.
      *> The positions the clause gives an item are the implementor's (§1985:VI.5.13.4 GR2: "The specific positioning
      *> is, however, determined by the implementor"), so no program here reads a position or a byte of the storage.
      *> What the standard does fix is observed: §1985:VI.5.13.4 GR1 (cite.py OK): "no other data item occupies any of
      *> the character positions between the leftmost and rightmost natural boundaries delimiting this data item", so
      *> a value stored in each synchronized item leaves its neighbours GA, GB, GC and GD as they were (leg 1), and
      *> each synchronized item keeps the value stored in it (leg 1). GR8 leaves the format of records holding
      *> synchronized items on the external media to the implementor, who must specify it, and a record written and
      *> read back through one description gives the values written (leg 2).
      *>   SYNC-ITEMS-INTACT
      *>   SYNC-RECORD-ROUNDTRIP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB6842E.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC.
           05  SA            PIC X.
           05  SN            PIC 9(4) COMP SYNC.
           05  SC            PIC X.
       WORKING-STORAGE SECTION.
       01  G.
           05  GA            PIC X VALUE "A".
           05  GN            PIC S9(4) COMP SYNCHRONIZED.
           05  GB            PIC X VALUE "B".
           05  FL            PIC 9(4) COMP SYNCHRONIZED LEFT.
           05  GC            PIC X VALUE "C".
           05  FR            PIC 9(4) COMP SYNC RIGHT.
           05  GD            PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO GN
           MOVE 5678 TO FL
           MOVE 4321 TO FR
           IF GA = "A" AND GB = "B" AND GC = "C" AND GD = "D"
              AND GN = 1234 AND FL = 5678 AND FR = 4321
              DISPLAY "SYNC-ITEMS-INTACT"
           ELSE
              DISPLAY "SYNC-ITEMS-DAMAGED"
           END-IF
           OPEN OUTPUT SF
           MOVE "X" TO SA
           MOVE 4242 TO SN
           MOVE "Y" TO SC
           WRITE SREC
           CLOSE SF
           OPEN INPUT SF
           READ SF AT END MOVE SPACE TO SA END-READ
           IF SA = "X" AND SN = 4242 AND SC = "Y"
              DISPLAY "SYNC-RECORD-ROUNDTRIP"
           ELSE
              DISPLAY "SYNC-RECORD-DAMAGED"
           END-IF
           CLOSE SF
           STOP RUN.
