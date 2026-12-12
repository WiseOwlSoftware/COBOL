      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 2002-GR-13_3_3-1
      *> rules: [2002-GR-13.3.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.3.3 GR1 - "A data-item format or table format VALUE
      *> clause specified in the file section is ignored except in the
      *> execution of the INITIALIZE statement. The initial value of a
      *> data item in the file section is undefined." The initial value
      *> is never asserted: each record is given a known content (MOVE
      *> ALL ".") before it is shown.
      *> The INITIALIZE readings are §2002:14.8.19.3 GR5c.1.b (a
      *> data-item or table format VALUE makes an item a receiver of
      *> the VALUE phrase), GR6 a) 3. (the sender is the VALUE literal,
      *> per occurrence for a table element) and GR6 c) (no phrase:
      *> SPACES for alphanumeric, ZEROES for numeric); the table VALUE
      *> places "AA" "BB" "CC" in occurrences 1, 2, 3 (§2002:13.16.61.3
      *> GR12).
      *> Legs (R is RA X(3) "ABC", RN 9(3) 123, RT X(2) OCCURS 3):
      *>   F-NUM   - INITIALIZE R NUMERIC TO VALUE: only RN takes its
      *>             VALUE, [...123......]; fails if the alphanumeric
      *>             or table VALUEs are applied too.
      *>   F-ALL   - INITIALIZE R ALL TO VALUE: data-item and table
      *>             format VALUEs both apply, [ABC123AABBCC].
      *>   F-NONE  - INITIALIZE R (no phrase): the VALUE clauses take
      *>             no part, [   000      ]; fails if a VALUE leaks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FSV1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2fsv1.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 RA PIC X(3) VALUE "ABC".
          05 RN PIC 9(3) VALUE 123.
          05 RT PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" "CC" FROM (1).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE ALL "." TO R.
           INITIALIZE R NUMERIC TO VALUE.
           DISPLAY "F-NUM=[" R "]".
           MOVE ALL "." TO R.
           INITIALIZE R ALL TO VALUE.
           DISPLAY "F-ALL=[" R "]".
           MOVE ALL "." TO R.
           INITIALIZE R.
           DISPLAY "F-NONE=[" R "]".
           CLOSE F.
           GOBACK.
       END PROGRAM G2FSV1.
      *>--- test
      *> id: g2-file-section-in-interface
      *> rules: [2002-SR-13.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.3.2 SR1 - "The file section shall not be specified
      *> within an interface definition." The method prototype SPEAK
      *> of interface G2FS03I (a method-definition in an
      *> interface-definition, §2002:10.5.1 NOTE) declares a FILE
      *> SECTION, so the case is refused at 2002 with COBOL1519 (the
      *> file-section placement check). §2002:10.5.2 SR5e ("The data
      *> division may contain only a linkage section") refuses the same
      *> line as well (COBOL2272). Why it can fail: the FILE SECTION in
      *> the interface is accepted, or the placement code is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FS03.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM G2FS03.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2FS03I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       FILE SECTION.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE G2FS03I.
      *>--- test
      *> id: g2-file-section-in-method
      *> rules: [2002-SR-13.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.3.2 SR1 - "Within a class definition, the file
      *> section may be specified only in a factory definition or an
      *> instance definition, but not in a method definition." Method
      *> M1 of class G2FS02C declares a FILE SECTION in its own data
      *> division, so the case is refused at 2002 (COBOL1519). The
      *> permitted placements are g2-file-section-placement. Why it can
      *> fail: the method's FILE SECTION is accepted, or another code
      *> is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FS02.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM G2FS02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2FS02C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       FILE SECTION.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M1.
       END OBJECT.
       END CLASS G2FS02C.
      *>--- test
      *> id: g2-file-section-placement
      *> rules: [2002-SR-13.3.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.3.2 SR1 - "The file section may be specified in a
      *> function definition or a program definition. Within a class
      *> definition, the file section may be specified only in a
      *> factory definition or an instance definition". Each of the
      *> four permitted source elements here owns a FILE SECTION with
      *> its own FD (the factory and instance definitions take an
      *> environment division of their own, §2002:10.5.1), and each
      *> element writes one record to its file, closes it, reopens it
      *> for input and reads the record back:
      *>   P=[PROG]  the program definition's file G2FSP
      *>   F=[FUNC]  the function definition G2FS01F's file G2FSF
      *>   C=[FACT]  the factory definition's file G2FSC (method FWR)
      *>   O=[INST]  the instance definition's file G2FSO (method OWR)
      *> The refused placements of the same rule (a method definition,
      *> an interface definition) are g2-file-section-in-method and
      *> g2-file-section-in-interface.
      *> Why each leg can fail: the FILE SECTION is refused in one of
      *> the four elements, or its FD is not bound to the element that
      *> declares it (the read returns another element's record or
      *> spaces).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FS01F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2FSF ASSIGN TO "g2fs01f.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD G2FSF.
       01 FREC PIC X(4).
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           OPEN OUTPUT G2FSF.
           MOVE "FUNC" TO FREC.
           WRITE FREC.
           CLOSE G2FSF.
           MOVE SPACES TO FREC.
           OPEN INPUT G2FSF.
           READ G2FSF.
           MOVE FREC TO R.
           CLOSE G2FSF.
           GOBACK.
       END FUNCTION G2FS01F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FS01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2FS01C
           FUNCTION G2FS01F.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2FSP ASSIGN TO "g2fs01p.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD G2FSP.
       01 PREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2FS01C.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT G2FSP.
           MOVE "PROG" TO PREC.
           WRITE PREC.
           CLOSE G2FSP.
           MOVE SPACES TO PREC.
           OPEN INPUT G2FSP.
           READ G2FSP.
           MOVE PREC TO W.
           CLOSE G2FSP.
           DISPLAY "P=[" W "]".
           MOVE FUNCTION G2FS01F TO W.
           DISPLAY "F=[" W "]".
           MOVE SPACES TO W.
           INVOKE G2FS01C "FWR" RETURNING W.
           DISPLAY "C=[" W "]".
           INVOKE G2FS01C "NEW" RETURNING O.
           MOVE SPACES TO W.
           INVOKE O "OWR" RETURNING W.
           DISPLAY "O=[" W "]".
           GOBACK.
       END PROGRAM G2FS01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2FS01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2FSC ASSIGN TO "g2fs01c.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD G2FSC.
       01 CREC PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. FWR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X(4).
       PROCEDURE DIVISION RETURNING RV.
           OPEN OUTPUT G2FSC.
           MOVE "FACT" TO CREC.
           WRITE CREC.
           CLOSE G2FSC.
           MOVE SPACES TO CREC.
           OPEN INPUT G2FSC.
           READ G2FSC.
           MOVE CREC TO RV.
           CLOSE G2FSC.
       END METHOD FWR.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2FSO ASSIGN TO "g2fs01o.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD G2FSO.
       01 OREC PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. OWR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X(4).
       PROCEDURE DIVISION RETURNING RV.
           OPEN OUTPUT G2FSO.
           MOVE "INST" TO OREC.
           WRITE OREC.
           CLOSE G2FSO.
           MOVE SPACES TO OREC.
           OPEN INPUT G2FSO.
           READ G2FSO.
           MOVE OREC TO RV.
           CLOSE G2FSO.
       END METHOD OWR.
       END OBJECT.
       END CLASS G2FS01C.
