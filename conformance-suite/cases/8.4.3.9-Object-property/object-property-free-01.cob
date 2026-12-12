*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1448_group_valued_property
*> rules: [GR-8.4.3.9.4-1, GR-8.4.3.9.4-2, GR-8.4.3.9.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1448 - an object property whose accessors describe a GROUP is a legal reference. ISO/IEC 1989:2023
      *> section 8.4.3.9.4 GR1: "The data description of temp-1 is the same as the data description of the item
      *> specified in the RETURNING phrase of the get property method."
      *>   cite.py: OK  8.4.3.9.4 1)  (General rules)
      *> GR2: "The data description of temp-2 is the same as the data description of the item specified as the USING
      *> parameter of the set property method."
      *>   cite.py: OK  8.4.3.9.4 2)  (General rules)
      *> GR3: "temp-1 and temp-2 are the same temporary data item, where temp-2 redefines temp-1."
      *>   cite.py: OK  8.4.3.9.4 3)  (General rules)
      *> SR5: "This object property may be specified wherever a data item with that description would be valid as a
      *> sending item." SR6 says the same for a receiving item.
      *>   cite.py: OK  8.4.3.9.3 5)  and  8.4.3.9.3 6)  (Syntax rules)
      *>
      *> DERIVATION. The class's group (R1 PIC 9(3), R2 PIC X(3)) holds "123DEF". A group is a valid MOVE sender,
      *> a valid MOVE receiver and a valid INSPECT subject, so each use of GRP OF A is legal.
      *> SEND (GR1, sending only): the GET runs, then the group moves into W: "123DEF".
      *> RECV (GR2, receiving only): the SET runs with the group "456XYZ" and the GET does NOT run for the MOVE;
      *> the later MOVE of the property into W runs the GET and reads "456XYZ".
      *> RMW (GR3, sending and receiving): INSPECT reads the group (GET), replaces every "X" by "Z" in it and
      *> stores it back (SET with "456ZYZ"); a last MOVE reads it again.
      *> The trace lines GET-CALLED / SET-CALLED prove which accessor ran, and in which order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1448GP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1448GC
           PROPERTY GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1448GC.
       01 W PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1448GC "NEW" RETURNING A.
           MOVE GRP OF A TO W.
           DISPLAY "SEND=" W.
           MOVE "456XYZ" TO GRP OF A.
           MOVE GRP OF A TO W.
           DISPLAY "RECV=" W.
           INSPECT GRP OF A REPLACING ALL "X" BY "Z".
           MOVE GRP OF A TO W.
           DISPLAY "RMW=" W.
           GOBACK.
       END PROGRAM PB1448GP.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1448GC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-GRP PIC X(6) VALUE "123DEF".
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY GRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R.
          05 R1 PIC 9(3).
          05 R2 PIC X(3).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           DISPLAY "GET-CALLED".
           MOVE W-GRP TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY GRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V.
          05 V1 PIC 9(3).
          05 V2 PIC X(3).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           DISPLAY "SET-CALLED " LK-V.
           MOVE LK-V TO W-GRP.
       END METHOD.
       END OBJECT.
       END CLASS PB1448GC.
*>--- test
*> id: l1c20-property-of-universal-reference
*> rules: [SR-8.4.3.9.3-2]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.9.3 SR2 — an object property whose identifier-1 is
      *> a universal object reference.
      *> "2) Identifier-1 shall be an object reference; neither a
      *>   universal object reference nor the predefined object
      *>   reference NULL shall be specified."
      *>   OK  §2023:8.4.3.9.3 SR2  (Syntax rules)
      *> U is USAGE OBJECT REFERENCE with no class or interface: a
      *> universal object reference (§3 definition: "object reference
      *> that is not restricted to a specific class or interface").
      *>   OK  §2023:3.175   (universal object reference)
      *> Everything else is valid: BAL is a REPOSITORY property (SR1)
      *> with a GET PROPERTY method in class L1C20LC (SR3), and the
      *> same statement with the typed reference A compiles. Expected
      *> rejection: COBOL2918 (property-object), the code of this rule alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C20LC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE L1C20LC.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE BAL OF U TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM L1C20L.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C20LC.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS L1C20LC.
*>--- test
*> id: pb1425-property-object-null
*> rules: [SR-8.4.3.9.3-2, FMT-8.4.3.9.2]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.9.3 SR2: "Identifier-1 shall be an object reference; neither a universal
      *>   object reference nor the predefined object reference NULL shall be specified." The object of the
      *>   object-property identifier BAL OF NULL is NULL, so it is refused by SR2 (COBOL2918, the code of
      *>   this rule alone) - never by a parse error: the object of a property is any identifier (8.4.3.1.3
      *>   SR1), and NULL is one (8.4.3.1.2 Format 6). Everything else is valid: BAL is a REPOSITORY property
      *>   (SR1) of class PB1425NC with a GET PROPERTY method (SR3), and BAL OF O compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425NN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425NC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1425NC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1425NC "NEW" RETURNING O
           DISPLAY BAL OF O
           DISPLAY BAL OF NULL
           STOP RUN.
       END PROGRAM PB1425NN.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1425NC.
*>--- test
*> id: pb1275_property_set_formats
*> rules: [SR-8.4.3.9.3-3, SR-8.4.3.9.3-5, SR-8.4.3.9.3-6, GR-13.18.42.4-1, GR-13.18.42.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1275 -- an object property of class object or pointer
      *> in the statements that store an object reference or a pointer.
      *> ISO 8.4.3.9.3 SR5/SR6: the property "may be specified wherever a
      *> data item with that description would be valid as a sending
      *> item" / "as a receiving item"; 8.4.3.9.4 GR1 (sending only: the
      *> GET runs), GR2 (receiving only: the SET runs, the GET does NOT)
      *> and GR3 (both: GET before, SET after).  13.18.42.4 GR1/GR2 give
      *> the implicit GET / SET methods the PROPERTY clause defines.
      *> Every line was refused COBOL0843 "outside the classified store
      *> taxonomy"; each expected value is DERIVED from the rules cited:
      *>  1 SAME   SET R OF A TO A (Format 5, R a receiving property, GR2)
      *>           then the relation R OF A = A (sending, GR1): the same
      *>           object (8.8.4.2.15).
      *>  2 SAME   SET B TO R OF A -- the property as the Format 5 SENDER.
      *>  3 SAME   SET Q OF A TO ADDRESS OF W (Format 7 receiver), then
      *>           SET P2 TO Q OF A (Format 7 sender): P2 holds W's address.
      *>  4 SAME   an object-reference property typed P1275D as the Format 5
      *>           receiver and sender (SET INNER OF A TO D / SET D2 TO
      *>           INNER OF A): D2 and D reference the same object.
      *>  5 SAME   SET Q OF A UP BY 2 (Format 10 reads and writes its
      *>           receiver: 8.4.3.9.4 GR3) equals ADDRESS OF W moved up by
      *>           2 bytes (14.9.39.4 GR20).
      *>  6 ALLOC  ALLOCATE 8 CHARACTERS RETURNING Q OF A stores the
      *>           address of the new storage (14.9.3.4 GR4): not NULL.
      *>  7 FREED  FREE Q OF A releases it and sets the pointer to NULL
      *>           (14.9.15.4 GR1 a)) -- read and written: 8.4.3.9.4 GR3.
      *>  8 ABCDEFGH  STRING ... INTO S OF A, where S is PROPERTY WITH NO
      *>           GET: identifier-3 "is the receiving operand" (14.9.43.3
      *>           SR10), so the property is used only as a receiving item
      *>           (GR2), SR3's GET is not required, and the SET stores the
      *>           eight transferred characters; SHOWS displays S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1275SF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1275C
           CLASS P1275D
           PROPERTY R
           PROPERTY Q
           PROPERTY INNER
           PROPERTY S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  USAGE OBJECT REFERENCE P1275C.
       01 B  USAGE OBJECT REFERENCE.
       01 D  USAGE OBJECT REFERENCE P1275D.
       01 D2 USAGE OBJECT REFERENCE P1275D.
       01 P2 USAGE POINTER.
       01 W  PIC X(8) VALUE "TARGET".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P1275C "NEW" RETURNING A.
           SET R OF A TO A.
           IF R OF A = A DISPLAY "1=SAME" ELSE DISPLAY "1=DIFF".
           SET B TO R OF A.
           IF B = A DISPLAY "2=SAME" ELSE DISPLAY "2=DIFF".
           SET Q OF A TO ADDRESS OF W.
           SET P2 TO Q OF A.
           IF P2 = ADDRESS OF W DISPLAY "3=SAME" ELSE DISPLAY "3=DIFF".
           INVOKE P1275D "NEW" RETURNING D.
           SET INNER OF A TO D.
           SET D2 TO INNER OF A.
           IF D2 = D DISPLAY "4=SAME" ELSE DISPLAY "4=DIFF".
           SET Q OF A UP BY 2.
           SET P2 TO ADDRESS OF W.
           SET P2 UP BY 2.
           IF Q OF A = P2 DISPLAY "5=SAME" ELSE DISPLAY "5=DIFF".
           ALLOCATE 8 CHARACTERS RETURNING Q OF A.
           IF Q OF A NOT = NULL DISPLAY "6=ALLOC"
           ELSE DISPLAY "6=NULL".
           FREE Q OF A.
           IF Q OF A = NULL DISPLAY "7=FREED" ELSE DISPLAY "7=LIVE".
           STRING "ABCD" "EFGH" DELIMITED BY SIZE INTO S OF A.
           DISPLAY "8=" WITH NO ADVANCING.
           INVOKE A "SHOWS".
           GOBACK.
       END PROGRAM PB1275SF.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1275C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P1275D.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     USAGE OBJECT REFERENCE PROPERTY.
       01 Q     USAGE POINTER PROPERTY.
       01 INNER USAGE OBJECT REFERENCE P1275D PROPERTY.
       01 S     PIC X(8) PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWS.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY S.
       END METHOD SHOWS.
       END OBJECT.
       END CLASS P1275C.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1275D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P1275D.
*>--- test
*> id: oo_property_explicit_ref
*> rules: [SR-8.4.3.9.3-5, SR-8.4.3.9.3-7, GR-11.7.4-6, GR-11.7.4-7]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOPRF2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CACC8
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CACC8.
       01 W PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CACC8 "NEW" RETURNING A.
           MOVE 7 TO BAL OF A.
           MOVE BAL OF A TO W.
           DISPLAY "W=" W.
           GOBACK.
       END PROGRAM OOPRF2.

       IDENTIFICATION DIVISION.
       CLASS-ID. CACC8 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           DISPLAY "GET-CALLED".
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           DISPLAY "SET-CALLED".
           MOVE LK-V TO W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS CACC8.
*>--- test
*> id: pb1275-set-property-no-set
*> rules: [SR-8.4.3.9.3-6]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.9.3 SR4: "If the object property is used as a receiving
      *> item, a set property method shall exist for property-name-1 in the
      *> object referenced by identifier-1".  R is PROPERTY WITH NO SET, so
      *> as the receiver of a Format 5 SET it has no set property method.
      *> Since kb/Work PB1275 a SET statement classifies its receivers (the
      *> store taxonomy is total), so the refusal names SR4 - it was the
      *> blanket "outside the classified store taxonomy" for every SET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1275N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1275NC
           PROPERTY R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1275NC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1275NC "NEW" RETURNING A.
           SET R OF A TO A.
           STOP RUN.
       END PROGRAM PB1275N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1275NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PROPERTY WITH NO SET.
       END OBJECT.
       END CLASS PB1275NC.
*>--- test
*> id: pb1450-property-accessor-descriptions-differ
*> rules: [SR-8.4.3.9.3-7, GR-8.4.3.9.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1450 - ISO/IEC 1989:2023 section 8.4.3.9.3 SR7: "The data description of the item specified in the
      *> RETURNING phrase of the get property method shall be the same as the data description of the item specified
      *> as the USING parameter of the set property method."
      *>   cite.py: OK  8.4.3.9.3 7)  (Syntax rules)
      *> The GET returns PIC 9(5) and the SET takes PIC X(3): two descriptions of one property. It compiled clean
      *> before and the property temp (modelled on the GET's item) crossed the SET's formal of another category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1450AD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1450AC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1450AC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1450AC "NEW" RETURNING A.
           MOVE 5 TO BAL OF A.
           DISPLAY BAL OF A.
           STOP RUN.
       END PROGRAM PB1450AD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1450AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           DISPLAY "SET:" LK-V.
       END METHOD.
       END OBJECT.
       END CLASS PB1450AC.
*>--- test
*> id: pb1450-property-accessors-split-across-inheritance
*> rules: [SR-8.4.3.9.3-7, GR-8.4.3.9.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1450 - ISO/IEC 1989:2023 section 8.4.3.9.3 SR7: "The data description of the item specified in the
      *> RETURNING phrase of the get property method shall be the same as the data description of the item specified
      *> as the USING parameter of the set property method."
      *>   cite.py: OK  8.4.3.9.3 7)  (Syntax rules)
      *> The pair is read as the class sees it: the GET is inherited from the superclass (PIC 9(5)) and the SET is
      *> written in the subclass (PIC X(3)), so the subclass's property has two descriptions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1450ID.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1450IS
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1450IS.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1450IS "NEW" RETURNING A.
           MOVE 5 TO BAL OF A.
           STOP RUN.
       END PROGRAM PB1450ID.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1450IB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS PB1450IB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1450IS INHERITS FROM PB1450IB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1450IB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           DISPLAY "SET:" LK-V.
       END METHOD.
       END OBJECT.
       END CLASS PB1450IS.
