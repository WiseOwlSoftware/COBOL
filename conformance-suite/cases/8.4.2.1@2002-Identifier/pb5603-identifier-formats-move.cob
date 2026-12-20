      *>--- conformance-case
      *> id: pb5603-identifier-formats-move
      *> rules: [2002-GR-8.4.2.1.3-1, 2002-SR-8.4.2.4.2-2,
      *>    2002-SR-8.4.2.5.2-1, 2002-GR-8.4.2.5.3-1,
      *>    2002-GR-8.4.2.5.3-6, 2002-GR-8.4.2.5.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The identifier forms of pb5603-send-identifier-formats as MOVE
      *> senders, so no message control system is involved. An inline
      *> invocation "references a temporary data item returned from
      *> invocation of a method" (§2002:8.4.2.4 p1); its identifier-1 is
      *> of class object, neither NULL nor universal (§2002:8.4.2.4.2
      *> SR2). An object view's identifier-1 is of class object
      *> (§2002:8.4.2.5.2 SR1) and is treated as though it had the
      *> description the AS phrase gives (§2002:8.4.2.5.3 GR1): AS
      *> RQ5603J an interface view (GR6), AS UNIVERSAL a universal one
      *> (GR7), and the object view applies before the inline
      *> invocation (§2002:8.4.2.1.3 GR1). Every leg can fail:
      *> - X: OB :: "GETX" returns "ABC";
      *> - Y: OU holds OB through a universal view, and OU AS RQ5603D
      *>   :: "GETY" invokes the class's GETY, returning "DEF";
      *> - I: OB AS RQ5603J :: "GETI" invokes GETI through the
      *>   interface, returning 2;
      *> - N: OB :: "GETN" returns 03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5603M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RQ5603D
           INTERFACE RQ5603J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE RQ5603D.
       01  OU USAGE OBJECT REFERENCE.
       01  W  PIC X(10).
       01  N1 PIC 9.
       01  N2 PIC 99.
       01  A1 PIC X.
       01  A2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE RQ5603D "NEW" RETURNING OB.
           SET OU TO OB AS UNIVERSAL.
           MOVE OB :: "GETX" TO W.
           DISPLAY "X " W.
           MOVE OU AS RQ5603D :: "GETY" TO W.
           DISPLAY "Y " W.
           MOVE OB AS RQ5603J :: "GETI" TO N1.
           MOVE N1 TO A1.
           DISPLAY "I " A1.
           MOVE OB :: "GETN" TO N2.
           MOVE N2 TO A2.
           DISPLAY "N " A2.
           STOP RUN.
       END PROGRAM PB5603M.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RQ5603J.
       PROCEDURE DIVISION.
       METHOD-ID. GETI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-I PIC 9.
       PROCEDURE DIVISION RETURNING LK-I.
       END METHOD GETI.
       END INTERFACE RQ5603J.
       IDENTIFICATION DIVISION.
       CLASS-ID. RQ5603D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE RQ5603J.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS RQ5603J.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(10).
       PROCEDURE DIVISION RETURNING LK-X.
           MOVE "ABC" TO LK-X.
       END METHOD GETX.
       METHOD-ID. GETY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-Y PIC X(10).
       PROCEDURE DIVISION RETURNING LK-Y.
           MOVE "DEF" TO LK-Y.
       END METHOD GETY.
       METHOD-ID. GETI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-I PIC 9.
       PROCEDURE DIVISION RETURNING LK-I.
           MOVE 2 TO LK-I.
       END METHOD GETI.
       METHOD-ID. GETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 99.
       PROCEDURE DIVISION RETURNING LK-N.
           MOVE 3 TO LK-N.
       END METHOD GETN.
       END OBJECT.
       END CLASS RQ5603D.
