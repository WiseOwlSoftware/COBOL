      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-property-cd-record-refused
      *> rules: [2002-SR-13.16.40.2-1]
      *>---
      *> §2002:13.16.40.2 SR1 - "The PROPERTY clause may be specified
      *> only in the working-storage section of a factory definition or
      *> an instance definition."  CD-X1 is in a record description
      *> entry following a CD entry in a program's communication
      *> section (§2002:A.1.1.2: "the elements allowed in a record
      *> description entry are explained in 8.5.1.2, Levels, and in
      *> 13.14, Data description entry"), which is neither, so the
      *> program is refused at the PROPERTY entry.  The accepted
      *> sibling, factory and instance working-storage, is
      *> g2-property-implicit-accessor-arms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRP02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-ST
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-DEST.
       01  CD-REC.
           05 CD-X1 PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       P-PARA.
           DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
      *>--- test
      *> id: g2-property-implicit-accessor-arms
      *> rules: [2002-SR-13.16.40.2-1, 2002-GR-13.16.40.3-1, 2002-GR-13.16.40.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.40.2 SR1 - "The PROPERTY clause may be specified
      *>   only in the working-storage section of a factory definition
      *>   or an instance definition": FP is in the FACTORY's
      *>   working-storage, the others in the OBJECT's; both accepted.
      *> §2002:13.16.40.3 GR1 / GR2 - with neither NO GET nor NO SET the
      *>   clause defines a GET and a SET method, one of three shapes:
      *>   class index, object or pointer: SET LS TO data-name / SET
      *>   data-name TO LS; alphanumeric-, national- or numeric-edited:
      *>   MOVE data-name TO LS (1:) / MOVE LS TO data-name(1:) ("reference
      *>   modification of the receiving item as the whole of itself
      *>   prevents the editing rules from being reapplied"); otherwise
      *>   a plain MOVE. LS has the subject's description without VALUE.
      *> §2002:8.4.2.9.3 GR1/GR2 - a sending property is temp-1 with the
      *>   GET's RETURNING description; a receiving one is temp-2 with
      *>   the SET's USING description, passed to the SET method.
      *> All citations: python scripts/spec/cite.py --check -> OK.
      *> Expected lines, derived:
      *>   FP=07     factory GET returns VALUE 7 (class-name-1 form).
      *>   FP=08     MOVE 8 TO FP OF G2PRKC: factory SET stores 8.
      *>   E=[ 12.50]  MOVE 12.5 to temp-2 (ZZ9.99) edits " 12.50"; the
      *>             SET moves it to E(1:), the GET moves E to LS(1:);
      *>             moved to X(6) unchanged.
      *>   AE=[AB CD ] MOVE "ABCD" to temp-2 (XXBXX) edits "AB CD". The
      *>             SET and GET both move through (1:), so no re-edit.
      *>             FAILS if either accessor used the plain MOVE: editing
      *>             "AB CD" into XXBXX again gives "AB  C" ([AB  C ]).
      *>   NE=SAME   the same for national-edited NNBNN: N"AB CD" back;
      *>             a re-edit would give N"AB  C" (NE=DIFF).
      *>   IX=004    SET IX OF A TO WX (occurrence 4) through the SET
      *>             shape; SET IDX TO IX OF A after SET IDX TO 1 through
      *>             the GET shape; SET WN TO IDX gives 4.
      *>   N=042     the otherwise arm: MOVE 42, read back as 9(3).
      *>   OB=SAME   class object: SET OB OF A TO A, then OB OF A = A.
      *>   PT=SAME   class pointer: SET PT OF A TO ADDRESS OF W, then
      *>             PT OF A = ADDRESS OF W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRK01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRKC
           PROPERTY FP
           PROPERTY E
           PROPERTY AE
           PROPERTY NE
           PROPERTY IX
           PROPERTY N
           PROPERTY OB
           PROPERTY PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  USAGE OBJECT REFERENCE G2PRKC.
       01 WX USAGE INDEX.
       01 WN PIC 9(3).
       01 WF PIC 9(2).
       01 WD PIC X(6).
       01 W  PIC X(4) VALUE "WXYZ".
       01 TB.
          05 TE PIC X OCCURS 9 INDEXED BY IDX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FP OF G2PRKC TO WF
           DISPLAY "FP=" WF
           MOVE 8 TO FP OF G2PRKC
           MOVE FP OF G2PRKC TO WF
           DISPLAY "FP=" WF
           INVOKE G2PRKC "NEW" RETURNING A
           MOVE 12.5 TO E OF A
           MOVE E OF A TO WD
           DISPLAY "E=[" WD "]"
           MOVE "ABCD" TO AE OF A
           MOVE AE OF A TO WD
           DISPLAY "AE=[" WD "]"
           MOVE N"ABCD" TO NE OF A
           IF NE OF A = N"AB CD"
               DISPLAY "NE=SAME"
           ELSE
               DISPLAY "NE=DIFF"
           END-IF
           SET IDX TO 4
           SET WX TO IDX
           SET IX OF A TO WX
           SET IDX TO 1
           SET IDX TO IX OF A
           SET WN TO IDX
           DISPLAY "IX=" WN
           MOVE 42 TO N OF A
           MOVE N OF A TO WN
           DISPLAY "N=" WN
           SET OB OF A TO A
           IF OB OF A = A
               DISPLAY "OB=SAME"
           ELSE
               DISPLAY "OB=DIFF"
           END-IF
           SET PT OF A TO ADDRESS OF W
           IF PT OF A = ADDRESS OF W
               DISPLAY "PT=SAME"
           ELSE
               DISPLAY "PT=DIFF"
           END-IF
           GOBACK.
       END PROGRAM G2PRK01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRKC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP PIC 9(2) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E  PIC ZZ9.99 PROPERTY.
       01 AE PIC XXBXX PROPERTY.
       01 NE PIC NNBNN PROPERTY.
       01 IX USAGE INDEX PROPERTY.
       01 N  PIC 9(3) PROPERTY.
       01 OB USAGE OBJECT REFERENCE PROPERTY.
       01 PT USAGE POINTER PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRKC.
      *>--- test
      *> id: g2-property-superclass-clause-name-refused
      *> rules: [2002-SR-13.16.40.2-4]
      *>---
      *> §2002:13.16.40.2 SR4 - "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass."  Superclass G2PRCB defines property-name P "by
      *> describing a data description entry with the PROPERTY clause"
      *> (the rule's NOTE); the PROPERTY subject of subclass G2PRCS is
      *> also P, so the program is refused at the P entry of G2PRCS.
      *> The accepted sibling is g2-property-superclass-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRS02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRCS
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2PRCS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2PRCS "NEW" RETURNING S
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
       END PROGRAM G2PRS02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRCB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRCB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRCS INHERITS FROM G2PRCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRCB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRCS.
      *>--- test
      *> id: g2-property-superclass-method-name-refused
      *> rules: [2002-SR-13.16.40.2-4]
      *>---
      *> §2002:13.16.40.2 SR4 - "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass."  Superclass G2PRMB defines property-name Q "by
      *> defining a method or a pair of methods with the PROPERTY
      *> phrase" (the rule's NOTE: METHOD-ID. GET PROPERTY Q); the
      *> PROPERTY subject of subclass G2PRMS is also Q, so the program
      *> is refused at the Q entry of G2PRMS.  The accepted sibling is
      *> g2-property-superclass-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRS03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRMS
           PROPERTY Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2PRMS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2PRMS "NEW" RETURNING S
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
       END PROGRAM G2PRS03.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRMB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-Q PIC 9.
       PROCEDURE DIVISION RETURNING LS-Q.
       Q-PARA.
           MOVE V TO LS-Q
           EXIT METHOD.
       END METHOD.
       END OBJECT.
       END CLASS G2PRMB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRMS INHERITS FROM G2PRMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRMB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRMS.
      *>--- test
      *> id: g2-property-superclass-names
      *> rules: [2002-SR-13.16.40.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.40.2 SR4 - "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass. NOTE A property-name may be defined in a superclass
      *> either by defining a method or a pair of methods with the
      *> PROPERTY phrase or by describing a data description entry with
      *> the PROPERTY clause."  The accepted form: superclass G2PRSB
      *> defines property-name P by the PROPERTY clause and Q by a GET
      *> PROPERTY method; the PROPERTY subject R of subclass G2PRSS is
      *> neither, so SR4 holds.  §2002:9.3.9: "The subclass has all the
      *> methods defined for the inherited class definition or
      *> definitions", so P and Q are properties of a G2PRSS object too.
      *> All citations: python scripts/spec/cite.py --check -> OK.
      *> Expected: P=1 (the clause's implicit GET of the inherited data,
      *> VALUE 1), Q=2 (the explicit GET method), R=3 (the subclass's own
      *> clause, VALUE 3).  The refused siblings, a subclass subject equal
      *> to each kind of superclass property-name, are
      *> g2-property-superclass-clause-name-refused and
      *> g2-property-superclass-method-name-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PRS01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRSS
           PROPERTY P
           PROPERTY Q
           PROPERTY R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2PRSS.
       01 W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2PRSS "NEW" RETURNING S
           MOVE P OF S TO W
           DISPLAY "P=" W
           MOVE Q OF S TO W
           DISPLAY "Q=" W
           MOVE R OF S TO W
           DISPLAY "R=" W
           GOBACK.
       END PROGRAM G2PRS01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRSB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-Q PIC 9.
       PROCEDURE DIVISION RETURNING LS-Q.
       Q-PARA.
           MOVE 2 TO LS-Q
           EXIT METHOD.
       END METHOD.
       END OBJECT.
       END CLASS G2PRSB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PRSS INHERITS FROM G2PRSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PRSB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9 VALUE 3 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2PRSS.
