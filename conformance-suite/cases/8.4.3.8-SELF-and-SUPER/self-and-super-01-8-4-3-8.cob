      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5580-super-on-second-arm
      *> rules: [GR-8.4.3.8.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> 8.4.3.8.4 GR3: "If SUPER is specified for a method invocation,
      *> the method resolution is based on the set of methods defined
      *> within the runtime class of the object that invoked the object
      *> referenced by SELF and ignores all the methods defined in the
      *> class containing the invocation and all the methods defined in
      *> any subclass of that class." (kb/Work PB5580, review R1-1.)
      *> P58ED INHERITS FROM P58EB P58EC; both inherit P58EA, and all
      *> three define the method M and the factory method FM; the M and
      *> FM of P58EB and P58EC each end with an unqualified SUPER.
      *> P58ED's lineage, depth-first left to right as the INHERITS
      *> clause writes it (2002 9.3.5 item L2.2), is P58ED P58EB P58EA
      *> P58EC.
      *> C-M / B-M / A-M - P58EC OF SUPER "M" runs P58EC's M (GR4).
      *>   Its SUPER "M", in an object of P58ED, ignores P58EC and its
      *>   subclass P58ED, so it selects P58EB's M; that one's SUPER
      *>   ignores P58EB and P58ED and selects P58EA's.
      *> B-M / A-M - INVOKE D "M" binds P58EB's M first.
      *> C-M / A-M - in an object of P58EC the same SUPER "M" selects
      *>   P58EA's M, the only class of P58EC's lineage past P58EC.
      *> C-FM / B-FM / A-FM and C-FM / A-FM - the same searches of the
      *>   factory methods, on the factory objects of P58ED and P58EC.
      *> Fails if SUPER binds once for every runtime class (A-M right
      *> after the first C-M), or skips the runtime class's lineage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58ED
           CLASS P58EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE P58ED.
       01 C USAGE OBJECT REFERENCE P58EC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58ED "NEW" RETURNING D.
           DISPLAY "-- C OF SUPER".
           INVOKE D "RUNC".
           DISPLAY "-- M".
           INVOKE D "M".
           DISPLAY "-- C".
           INVOKE P58EC "NEW" RETURNING C.
           INVOKE C "M".
           DISPLAY "-- FACTORY".
           INVOKE P58ED "RUNF".
           INVOKE P58EC "FM".
           GOBACK.
       END PROGRAM PB5580E.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
           DISPLAY "A-FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EB INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-FM".
           INVOKE SUPER "FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EC INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-FM".
           INVOKE SUPER "FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58ED INHERITS FROM P58EB P58EC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EB
           CLASS P58EC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNF.
       PROCEDURE DIVISION.
           INVOKE P58EC OF SUPER "FM".
       END METHOD RUNF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNC.
       PROCEDURE DIVISION.
           INVOKE P58EC OF SUPER "M".
       END METHOD RUNC.
       END OBJECT.
       END CLASS P58ED.
      *>--- test
      *> id: pb5580-super-through-copy
      *> rules: [GR-8.4.3.8.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> 8.4.3.8.4 GR4: "If object-class-name-1 is specified, the
      *> search for the method shall include only those methods
      *> defined for object-class-name-1." (kb/Work PB5580). P58SC
      *> INHERITS FROM P58SA P58SB, both of which inherit BASE, and
      *> P58SA overrides FactoryObject.
      *> SC-WHO - in P58SC's ASKC, P58SB OF SUPER "FactoryObject"
      *>   searches only P58SB's methods, so it selects BASE's
      *>   FactoryObject (16.2.2.2 GR1: it returns the factory object
      *>   of the class of the object), although the method below
      *>   P58SC in its lineage is P58SA's override; the factory it
      *>   returns creates an object of P58SC.
      *> A-FO / NULL - INVOKE O "FactoryObject" binds P58SA's override
      *>   (P58SC's lineage P58SC P58SA BASE P58SB), which returns NULL.
      *> Fails if the qualified SUPER runs P58SA's override (A-FO and a
      *> NULL factory), or if it cannot reach BASE's method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P58SC.
       01 O2 USAGE OBJECT REFERENCE P58SC.
       01 F USAGE OBJECT REFERENCE FACTORY OF P58SC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58SC "NEW" RETURNING O.
           INVOKE O "ASKC" RETURNING F.
           INVOKE F "NEW" RETURNING O2.
           INVOKE O2 "WHO".
           INVOKE O "FactoryObject" RETURNING F.
           IF F = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF.
           GOBACK.
       END PROGRAM PB5580T.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FactoryObject OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-FO".
           SET R TO NULL.
       END METHOD FactoryObject.
       END OBJECT.
       END CLASS P58SA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P58SB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SC INHERITS FROM P58SA P58SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SA
           CLASS P58SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ASKC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE P58SB OF SUPER "FactoryObject" RETURNING R.
       END METHOD ASKC.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "SC-WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58SC.
      *>--- test
      *> id: pb388-set-object-ref-self-outside-method
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.3.8.3 SR1 — "This identifier format may be specified
      *> only in a method definition." SELF is the predefined object
      *> reference for the object the CURRENT METHOD is executing on
      *> (§2023:8.4.3.8.1), and a PROGRAM has no such object, so
      *> SET identifier TO SELF is refused in a program at every edition
      *> that has the format (COBOL-2002 introduced it).
      *>
      *> ⛔ AND THE CITATION IS THE OTHER HALF OF WHAT THIS PINS. The
      *> message cited §2023:14.9.39.3 SR12c, which answers a DIFFERENT
      *> question — SR12 governs a receiver described with an
      *> object-class-name, and its c)3./c)4. are about the FACTORY vs
      *> INSTANCE placement of a method that exists. WS-OBJ below is a
      *> UNIVERSAL object reference, which SR12 never reaches at all.
      *>
      *> ⛔ THE SECOND ARM OF THE ELISION SWEEP (kb/Work PB388). This
      *> message read `SET … TO SELF` while targetRefs was in scope, so
      *> the renderer's ASCII transliteration showed `SET . TO SELF`.
      *> Its twin is pb388-set-pointer-self-sender.cob, which is the
      *> SAME defect one general format over (Format 7's carrier arm,
      *> COBOL0869). Two arms, one repair: the receiving list is
      *> named through SetFormatSelection.Written at both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB388-SET-OBJ-SELF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-OBJ TO SELF.
           GOBACK.
      *>--- test
      *> id: pb4444-invoke-self-outside-method-position
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.3.8.3 SR1 - "This identifier format may be
      *> specified only in a method definition." SELF written as the
      *> receiver of an INVOKE in a PROGRAM is refused at every edition
      *> that has the format (COBOL-2002 introduced it), and kb/Work
      *> PB4444 pins WHERE: the refusal is about the word SELF, so it
      *> is reported at the word (column 19 of the statement below),
      *> not at the INVOKE keyword that opens the statement (column 12).
      *> A bare SELF has no qualifier node, which is what used to leave
      *> the position at the enclosing statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4444A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           INVOKE SELF "M".
           STOP RUN.
      *>--- test
      *> id: pb4652-invoke-null-using-self-outside-method-position
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.8.3 SR1 - SELF as an argument of INVOKE NULL in a PROGRAM is refused at the
      *> word SELF (kb/Work PB4652), not at the INVOKE keyword.
      *> The word sits at (line 17, column 34) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           INVOKE NULL "M" USING SELF.
           STOP RUN.
      *>--- test
      *> id: pb4652-object-view-self-outside-method-position
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.8.3 SR1 - SELF as the identifier-1 of an object-view in a PROGRAM is refused at
      *> the word SELF (kb/Work PB4652), not at the statement that holds the view.
      *> The word sits at (line 17, column 15) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           IF SELF AS UNIVERSAL = O DISPLAY 'Y' END-IF.
           STOP RUN.
      *>--- test
      *> id: pb4652-raise-self-outside-method-position
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.8.3 SR1 - RAISE SELF in a PROGRAM is refused at the word SELF (kb/Work PB4652),
      *> not at the RAISE keyword.
      *> The word sits at (line 17, column 18) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           RAISE SELF.
           STOP RUN.
      *>--- test
      *> id: pb4652-relation-self-outside-method-position
      *> rules: [SR-8.4.3.8.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.8.3 SR1 - This identifier format may be specified only in a method definition.
      *> SELF written as a relation operand in a PROGRAM is refused at the word (kb/Work PB4652),
      *> not at the IF keyword that opens the statement.
      *> The word sits at (line 18, column 19) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           IF O = SELF DISPLAY 'Y' END-IF.
           STOP RUN.
      *>--- test
      *> id: pb1551-call-by-reference-self
      *> rules: [SR-8.4.3.8.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1551 review R1-1 - ISO 14.9.4.3 SR5: "If the BY
      *> REFERENCE phrase is specified or implied for an identifier-2
      *> and identifier-2 is not an address-identifier, it is a
      *> receiving operand" (cite.py: OK 14.9.4.3 5)), and ISO 8.4.3.8.3
      *> SR2: "This identifier format shall not be specified as a
      *> receiving operand." (cite.py: OK 8.4.3.8.3 2)). BY CONTENT SELF
      *> is the legal sending form; BY REFERENCE SELF makes SELF a
      *> receiving operand, refused by SR2 (COBOL3978) - it was a
      *> parse error re-coded to 8.9 (COBOL0901, a reserved word
      *> misused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551CRM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551CRM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551CRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           CALL "PB1551XX" USING BY CONTENT SELF
           CALL "PB1551XX" USING BY REFERENCE SELF.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551CRC.
      *>--- test
      *> id: pb1551-call-implied-reference-self
      *> rules: [SR-8.4.3.8.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1551 review R1-1 - ISO 14.9.4.3 SR5 makes
      *> identifier-2 a receiving operand when BY REFERENCE is
      *> "specified or implied" (cite.py: OK 14.9.4.3 5)), and 14.9.4.4
      *> GR5 makes the BY REFERENCE phrase transitive (cite.py: OK
      *> 14.9.4.4 5)): with no phrase written, Format 1 passes the
      *> keyword-less SELF BY REFERENCE, so ISO 8.4.3.8.3 SR2 (cite.py:
      *> OK 8.4.3.8.3 2)) refuses it (COBOL3978). It was refused as a
      *> function-identifier temporary, which SELF is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551CIM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551CIM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551CIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           CALL "PB1551XX" USING SELF.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551CIC.
      *>--- test
      *> id: pb1551-invoke-universal-self
      *> rules: [SR-8.4.3.8.3-2, SR-14.9.23.3-20]
      *> portable: unverified
      *>---
      *> kb/Work PB1551 review R1-1 - ISO 14.9.23.3 SR6: through a
      *> universal object reference "the BY REFERENCE phrase, if not
      *> specified explicitly, is assumed implicitly" (cite.py: OK
      *> 14.9.23.3 6)), so the keyword-less SELF is identifier-3, a
      *> receiving operand by SR20 (cite.py: OK 14.9.23.3 20)), and ISO
      *> 8.4.3.8.3 SR2 refuses it (cite.py: OK 8.4.3.8.3 2)) -
      *> COBOL3978. It was refused as "a literal or arithmetic-
      *> expression argument", which SELF is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551IUM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551IUM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551IUC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           INVOKE O "M" USING SELF.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551IUC.
