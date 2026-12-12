      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2mid06-interface-prototype-same-name
      *> rules: [2002-SR-11.6.2-4]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR4b - "no inherited method prototype shall have the
      *> same name as the method prototype declared by this method
      *> definition." G2MIDJ inherits G2MIDI's prototype M and declares a
      *> prototype M taking one parameter: the same NAME, whatever the
      *> parameters, is refused at 2002 (OVERRIDE cannot rescue it: SR2
      *> bars OVERRIDE in a prototype). Expected on G2MIDJ's METHOD-ID
      *> line.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE G2MIDI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDJ INHERITS FROM G2MIDI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G2MIDI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X.
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE G2MIDJ.
      *>--- test
      *> id: g2mid07-set-property-single-using
      *> rules: [2002-SR-11.6.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR7 - "If the SET phrase is specified, then the
      *> method shall have a single USING parameter specified in the
      *> procedure division header and no RETURNING phrase." The SET
      *> PROPERTY BAL method below has exactly that shape (one USING, no
      *> RETURNING) and must be accepted; §2002:11.6.3 GR7 - "If the SET
      *> phrase is specified, this method is a set property method for
      *> property-name-1." so MOVE 42 TO BAL OF OB runs it and the GET
      *> PROPERTY BAL method (SR6 shape: no USING, one RETURNING) reads
      *> W-BAL back. The SET body stores the DOUBLE of its argument, so
      *> "BAL=0084" shows the SET method body ran: 42 in, 0084 out.
      *> Second leg: 2002's SR7 asks the SHAPE only. It has no ban on an
      *> ACTIVE-CLASS USING parameter (2014 added that; 2023 11.7.3 SR7's
      *> second sentence), and §2002:13.16.58.2 SR15 admits ACTIVE-CLASS in
      *> an instance definition and a method's linkage, so SET PROPERTY PEER USING an OBJECT REFERENCE
      *> ACTIVE-CLASS item is legal at 2002 and the compilation group
      *> must be accepted (at 2014 and 2023 the same source is refused,
      *> COBOL2790). Fails if the legal SET shape is refused, if the 2014
      *> ACTIVE-CLASS ban is applied at 2002, or if the SET method body
      *> does not run (a value other than 0084).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MID07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDS
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE G2MIDS.
       01  V  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2MIDS "NEW" RETURNING OB.
           MOVE 42 TO BAL OF OB.
           MOVE BAL OF OB TO V.
           DISPLAY "BAL=" V.
           GOBACK.
       END PROGRAM G2MID07.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-BAL PIC 9(4) VALUE 0.
       01  W-PEER USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-V PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
           COMPUTE W-BAL = LK-V * 2.
       END METHOD.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY PEER.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK-P.
           SET W-PEER TO LK-P.
       END METHOD.
       END OBJECT.
       END CLASS G2MIDS.
      *>--- test
      *> id: g2mid08-set-property-returning
      *> rules: [2002-SR-11.6.2-7]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR7 - "the method shall have a single USING
      *> parameter specified in the procedure division header and no
      *> RETURNING phrase." SET PROPERTY PX has no USING parameter and a
      *> RETURNING phrase: both halves violated, nothing else (no other
      *> PX method, PX is not a working-storage data-name, so SR5 does not
      *> apply). The refusal is expected on the METHOD-ID line.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY PX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-R PIC X.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE "R" TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS G2MIDR.
