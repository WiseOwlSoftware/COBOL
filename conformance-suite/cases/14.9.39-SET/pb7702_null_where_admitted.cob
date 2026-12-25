*>--- conformance-case
*> id: pb7702_null_where_admitted
*> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
*>    2002-SR-14.8.35.2-19, GR-8.4.3.11.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB7702. SR19 of the SET statement (§2002:14.8.35.2, §2014:14.9.35.2, §2023:14.9.39.3): "If identifier-5 references a
      *> restricted data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer restricted
      *> to the same type. If data-name-1 is a strongly-typed group item or a restricted pointer, identifier-6 shall reference a
      *> data-pointer restricted to the type of data-name-1." The second sentence, of the receiver ADDRESS OF data-name-1, has no
      *> NULL, which is a data-pointer restricted to no type.
      *> NULL stays admitted for a restricted identifier-5 (P), and for the address of an item that is neither strongly typed nor
      *> a restricted pointer (W of a weak type, U of none). P holds the null address by the SET, and a strongly-typed item's
      *> implicit pointer takes it from P, which is restricted to the type of V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7702C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 F PIC 9(4).
       01 TP TYPEDEF USAGE POINTER TO TS.
       01 TW TYPEDEF.
          05 G PIC 9(4).
       01 V TYPE TS BASED.
       01 W TYPE TW BASED.
       01 U PIC X BASED.
       01 P TYPE TP.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE V RETURNING P
           IF P = NULL DISPLAY "P NULL" ELSE DISPLAY "P SET" END-IF
           FREE P
           SET P TO NULL
           SET ADDRESS OF V TO P
           SET P TO ADDRESS OF V
           IF P = NULL DISPLAY "P NULL" ELSE DISPLAY "P SET" END-IF
           ALLOCATE W
           SET ADDRESS OF W TO NULL
           SET Q TO ADDRESS OF W
           IF Q = NULL DISPLAY "W NULL" ELSE DISPLAY "W SET" END-IF
           ALLOCATE U
           SET ADDRESS OF U TO NULL
           SET Q TO ADDRESS OF U
           IF Q = NULL DISPLAY "U NULL" ELSE DISPLAY "U SET" END-IF
           STOP RUN.
