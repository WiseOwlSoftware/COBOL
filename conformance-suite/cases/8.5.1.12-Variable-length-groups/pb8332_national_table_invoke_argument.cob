      *>--- conformance-case
      *> id: pb8332_national_table_invoke_argument
      *> rules: [GR-8.5.1.12.1-1, GR-8.5.1.12.1-2, GR-14.2.3-8,
      *>    2014-GR-8.5.1.9-1, 2014-SR-14.8.2.1-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the group moves carry the bytes of national items,
      *> whose representation is the implementor's (13.18.60.4 GR6).
      *>
      *> kb/Work PB8332: a group with a table of national elements as
      *> the argument of an INVOKE, opposite a compatible formal.
      *>
      *> ISO 14.8.2.2: if either is a variable-length group, the formal
      *> parameter and the argument "shall be compatible, as described
      *> in 8.5.1.12". 14.2.3 GR8: passed by reference, the formal
      *> "occupies the same storage area as the argument".
      *>
      *> M1: the argument's table has two occurrences and the formal's
      *> has three; the third is seen as national spaces (8.5.1.12.3
      *> with 14.6.9.2). The method stores in the first occurrence and
      *> after the table, and the argument keeps two occurrences (1).
      *> M2: the formal's table is dynamic and has the capacity 3 of the
      *> argument's; its stores leave an argument passed by content
      *> alone (2) and reach one passed by reference (3).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8332C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X(3).
          05 AT1 PIC N USAGE NATIONAL OCCURS 3.
          05 AQ PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE A.
           IF AT1 (1) = N"n" AND AT1 (2) = N"m" AND AT1 (3) = SPACES
              DISPLAY "M1 " AP AQ ELSE DISPLAY "M1 ?".
           MOVE N"z" TO AT1 (1). MOVE "uvw" TO AQ.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X(3).
          05 AT1 PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN AC FROM 1 TO 6.
          05 AQ PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE A.
           MOVE AC TO N.
           IF AT1 (1) = N"z" AND AT1 (2) = N"m" AND AT1 (3) = N"3"
              DISPLAY "M2 " AP AQ N ELSE DISPLAY "M2 ?".
           MOVE N"y" TO AT1 (2). MOVE "rst" TO AQ.
       END METHOD M2.
       END FACTORY.
       END CLASS PB8332C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8332C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VP PIC X(3) VALUE "ABC".
          05 VT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
          05 VQ PIC X(3) VALUE "DEF".
       01 R.
          05 RP PIC X(3).
          05 RT PIC N USAGE NATIONAL OCCURS 3.
          05 RQ PIC X(3).
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 2. MOVE N"n" TO VT (1). MOVE N"m" TO VT (2).
           INVOKE PB8332C "M1" USING BY REFERENCE V.
           MOVE VC TO N.
           IF VT (1) = N"z" AND VT (2) = N"m"
              DISPLAY "1 " VP VQ N ELSE DISPLAY "1 ?".
           MOVE V TO R. MOVE N"3" TO RT (3).
           INVOKE PB8332C "M2" USING BY CONTENT R.
           IF RT (2) = N"m" DISPLAY "2 " RP RQ ELSE DISPLAY "2 ?".
           INVOKE PB8332C "M2" USING BY REFERENCE R.
           IF RT (2) = N"y" AND RT (3) = N"3"
              DISPLAY "3 " RP RQ ELSE DISPLAY "3 ?".
           STOP RUN.
       END PROGRAM PB8332I.
