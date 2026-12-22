      *>--- conformance-case
      *> id: pb7851_property_through_type_and_same_as
      *> rules: [SR-13.18.42.3-3, 2002-SR-13.16.40.2-3,
      *>    2014-SR-13.18.42.2-3, GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1, GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2023:13.18.57.4 GR1: "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had
      *> been coded in place of the TYPE clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is
      *> as though the data description identified by data-name-1 had
      *> been coded in place of the SAME AS clause"; its list of
      *> excluded clauses does not name PROPERTY.
      *> So a member of a type declaration, of a strong one and of a
      *> type inside a type, and the subject of a SAME AS clause,
      *> define the properties their descriptions name, in object and
      *> factory data alike. A PROPERTY clause beside a TYPE clause
      *> of an elementary type is for an elementary item (SR3).
      *> Each property is read, stored through its set method and
      *> read again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP20.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP20C
           PROPERTY WX
           PROPERTY SX
           PROPERTY NX
           PROPERTY AX
           PROPERTY EX
           PROPERTY FX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE R11PRP20C.
       01 R PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP20C "NEW" RETURNING OB.
           MOVE WX OF OB TO R.
           DISPLAY "WEAK [" R "]".
           MOVE "W2" TO WX OF OB.
           MOVE WX OF OB TO R.
           DISPLAY "WEAK [" R "]".
           MOVE SX OF OB TO R.
           DISPLAY "STRONG [" R "]".
           MOVE "S2" TO SX OF OB.
           MOVE SX OF OB TO R.
           DISPLAY "STRONG [" R "]".
           MOVE NX OF OB TO R.
           DISPLAY "NESTED [" R "]".
           MOVE "N2" TO NX OF OB.
           MOVE NX OF OB TO R.
           DISPLAY "NESTED [" R "]".
           MOVE AX OF OB TO R.
           DISPLAY "SAME AS [" R "]".
           MOVE "A2" TO AX OF OB.
           MOVE AX OF OB TO R.
           DISPLAY "SAME AS [" R "]".
           MOVE EX OF OB TO R.
           DISPLAY "ELEMENTARY [" R "]".
           MOVE "E2" TO EX OF OB.
           MOVE EX OF OB TO R.
           DISPLAY "ELEMENTARY [" R "]".
           MOVE FX OF R11PRP20C TO R.
           DISPLAY "FACTORY [" R "]".
           MOVE "F2" TO FX OF R11PRP20C.
           MOVE FX OF R11PRP20C TO R.
           DISPLAY "FACTORY [" R "]".
           STOP RUN.
       END PROGRAM R11PRP20.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP20C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FT TYPEDEF.
          05 FX PIC XX VALUE "FA" PROPERTY.
       01 FG TYPE FT.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WT TYPEDEF.
          05 WX PIC XX VALUE "W1" PROPERTY.
       01 WG TYPE WT.
       01 ST TYPEDEF STRONG.
          05 SX PIC XX VALUE "S1" PROPERTY.
       01 SG TYPE ST.
       01 NU TYPEDEF.
          05 NX PIC XX VALUE "N1" PROPERTY.
       01 NT TYPEDEF.
          05 NM TYPE NU.
       01 NG TYPE NT.
       01 AS1 PIC XX VALUE "A1" PROPERTY.
       01 AX SAME AS AS1.
       01 ET TYPEDEF PIC XX VALUE "E1".
       01 EX TYPE ET PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS R11PRP20C.
