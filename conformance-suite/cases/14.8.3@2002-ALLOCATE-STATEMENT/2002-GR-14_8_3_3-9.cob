      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-9
      *> rules: [2002-GR-14.8.3.3-9, 2014-GR-14.9.3.3-9, GR-14.9.3.4-9,
      *>    2002-SR-14.8.3.2-5, 2014-SR-14.9.3.2-5, SR-14.9.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.3.3 GR9 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The pointer is a member of a strongly typed based group: a
      *> data-pointer is referenced in ALLOCATE only in its RETURNING
      *> phrase (§2002:13.16.58.2 SR8), so it is not data-name-1.
      *> "Data items of class object or class pointer in the allocated
      *> storage are initialized to null", here without an INITIALIZE
      *> clause in an OPTIONS paragraph. Fails if they are null only
      *> where that clause fills the storage.
      *> P is then set, the storage is freed, and G is allocated again:
      *> storage that is handed out as it comes back holds the old P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 P USAGE POINTER.
          05 O USAGE OBJECT REFERENCE.
       01 G TYPE T BASED.
       01 TQ IS TYPEDEF USAGE POINTER TO T.
       01 Q TYPE TQ.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           ALLOCATE G RETURNING Q
           PERFORM SHOW-NULLS
           SET P TO ADDRESS OF W
           PERFORM SHOW-NULLS
           FREE Q
           ALLOCATE G
           PERFORM SHOW-NULLS
           STOP RUN.
       SHOW-NULLS.
           IF P = NULL
              DISPLAY "P NULL"
           ELSE
              DISPLAY "P NOT NULL"
           END-IF
           IF O = NULL
              DISPLAY "O NULL"
           ELSE
              DISPLAY "O NOT NULL"
           END-IF.
