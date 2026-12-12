*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: based_pointer
*> rules: [GR-13.18.5.4-1, GR-14.9.39.4-13, FMT-13.18.5.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.5 / §2023:14.9.39 / §2023:8.4.3 — BASED data + ADDRESS OF + SET ADDRESS OF (COBOL-2002).
      *> A BASED item has NO storage of its own; it is addressed at use time through its data-address
      *> pointer (a managed ManagedPointer, never an 8-byte handle). Slice 1b boundary 2:
      *>   SET p TO ADDRESS OF x   — take a managed pointer to x's storage (x becomes byte-backed).
      *>   SET ADDRESS OF b TO p   — rebase the BASED item b onto that storage.
      *>   a reference to b then reads (DISPLAY) and writes (MOVE) x's bytes through the pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC X(5) VALUE "HELLO".
       01 P  USAGE POINTER.
       01 B  PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN.
      *> Point P at X, then make the BASED item B address X's storage.
           SET P TO ADDRESS OF X.
           SET ADDRESS OF B TO P.
      *> Reading B reads X's bytes through the pointer.
           DISPLAY "B=" B.
      *> Writing through B updates X's storage (same bytes).
           MOVE "WORLD" TO B.
           DISPLAY "X=" X.
           GOBACK.
END PROGRAM BASEDPTR.
*>--- test
*> id: ec_data_ptr_null
*> rules: [GR-13.18.5.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:13.18.5.4 GR3: "If the subject of the entry or any item subordinate to it is referenced directly
      *> or indirectly while its address is NULL, the EC-DATA-PTR-NULL exception condition is set to exist."
      *> Table 13: Fatal — so the USE declarative runs and RESUME AT NEXT STATEMENT (§2023:14.9.33) is what keeps the
      *> run unit alive past the failed reference; without it §2023:14.6.13.1.3 #5 terminates abnormally.
      *>
      *> B is BASED and its address is never SET, so DISPLAY B dereferences a NULL data-address pointer. Before
      *> this fix CobolPtr.Deref threw a CobolFatalException directly without setting the last-exception status
      *> and with no emitted statement guard, so the declarative could never select and the run unit died.
      *>
      *> ⚠ The dereference throws whether or not checking is enabled — the owner's decided rule, because
      *> §2023:13.18.5.4 GR3/GR4 name NO outcome for the unchecked case and Deref must return a StorageCell, so
      *> "lenient" could only mean continuing on a fabricated cell. Every surveyed COBOL hard-stops here. What
      *> checking ON adds is the NAMED condition and the chance to handle it, which is what this golden proves.
      >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECPTRNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY B.
           DISPLAY "AFTER".
           STOP RUN.
*>--- test
*> id: pb1216_ls_and_cancel_pointer_lifetime
*> rules: [GR-13.18.5.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1216 - a data pointer into storage whose life has
      *> ENDED is not a valid address: a LOCAL-STORAGE item after its
      *> activation returns, a WORKING-STORAGE item after CANCEL.
      *> §2023:13.18.5.4 GR4: "If the subject of the entry is referenced while
      *>   its address is not NULL and not a valid address of storage,
      *>   the EC-BOUND-PTR exception condition is set to exist."
      *>   OK  §2023:13.18.5.4 GR4  (General rules)
      *> §2023:8.6.5: "The association may cease to exist because the actual
      *>   data no longer exists, as specified 8.6.4"  OK  §2023:8.6.5
      *> §2023:8.6.4: LOCAL-STORAGE "persists while that instance of the
      *>   runtime element is in active state"; a static item persists
      *>   to "the execution of a CANCEL statement of a program that
      *>   directly or indirectly contains the items".  OK  §2023:8.6.4
      *> §2023:14.9.33.4 GR2: RESUME AT NEXT STATEMENT continues after the
      *>   interrupted statement (the MOVE B TO W4), so W4 keeps "....".
      *> DERIVATION. LS [....]: SUBLS returned ADDRESS OF its LOCAL-
      *>   STORAGE item; its activation ended, so MOVE B raises (HANDLED)
      *>   and W4 is unchanged. WS-LIVE [WWWW]: SUBWS is not cancelled,
      *>   its WORKING-STORAGE persists: no raise. WS-CANCELLED [....]:
      *>   after CANCEL the old storage is gone: HANDLED, unchanged.
      *>   OWN [OWNS]: a pointer to the caller's own WORKING-STORAGE is
      *>   valid throughout.
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 W4 PIC X(4) VALUE "....".
       01 OWN PIC X(4) VALUE "OWNS".
       01 OWNP USAGE POINTER.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BP SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       D-BP-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           SET OWNP TO ADDRESS OF OWN
           CALL "PB1216LS" RETURNING P
           SET ADDRESS OF B TO P
           MOVE B TO W4
           DISPLAY "LS [" W4 "]"
           MOVE "...." TO W4
           CALL "PB1216WS" RETURNING P
           SET ADDRESS OF B TO P
           MOVE B TO W4
           DISPLAY "WS-LIVE [" W4 "]"
           CANCEL "PB1216WS"
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "WS-CANCELLED [" W4 "]"
           SET ADDRESS OF B TO OWNP
           MOVE B TO W4
           DISPLAY "OWN [" W4 "]"
           STOP RUN.
       END PROGRAM PB1216A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216LS.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L PIC X(4) VALUE "LLLL".
       LINKAGE SECTION.
       01 RP USAGE POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ADDRESS OF L
           GOBACK.
       END PROGRAM PB1216LS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WV PIC X(4) VALUE "WWWW".
       LINKAGE SECTION.
       01 RP USAGE POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ADDRESS OF WV
           GOBACK.
       END PROGRAM PB1216WS.
*>--- test
*> id: pb1216_method_pointer_lifetime
*> rules: [GR-13.18.5.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1216 - pointer lifetime for a METHOD: a method is a
      *> runtime element, so its LOCAL-STORAGE ends with the activation
      *> (§2023:8.6.4, §2023:8.6.5, §2023:13.18.5.4 GR4 as in pb1216_ls_and_cancel_
      *> pointer_lifetime) while the OBJECT's WORKING-STORAGE (instance
      *> data; a method has none, §2023:13.5.3 SR1) persists with the object
      *> (§2023:8.6.4 static item; §2023:11.7).  The object-data leg allocates
      *> a BASED item of the OBJECT's working-storage and returns its
      *> address: §2023:8.4.3.11.3 SR1 forbids ADDRESS OF an item "defined
      *> in the working-storage or file section of an object", so
      *> ALLOCATE (§2023:14.9.3), whose storage lives until FREE, is the
      *> conforming way to hand the invoker an address into instance
      *> data (kb/Work PB1062).
      *> DERIVATION. METHOD-LS: HANDLED, [....] (W4 unchanged after the
      *> resumed MOVE). METHOD-WS [MWWW]: the instance's allocation is alive.
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1216K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1216K.
       01 P USAGE POINTER.
       01 W4 PIC X(4) VALUE "....".
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BP SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       D-BP-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           INVOKE PB1216K "NEW" RETURNING O
           INVOKE O "LSADDR" RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "METHOD-LS [" W4 "]"
           INVOKE O "WSADDR" RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "METHOD-WS [" W4 "]"
           STOP RUN.
       END PROGRAM PB1216C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1216K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WW PIC X(4) BASED.
       PROCEDURE DIVISION.
       METHOD-ID. LSADDR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LL PIC X(4) VALUE "MLLL".
       LINKAGE SECTION.
       01 LR USAGE POINTER.
       PROCEDURE DIVISION RETURNING LR.
           SET LR TO ADDRESS OF LL.
           GOBACK.
       END METHOD LSADDR.
       METHOD-ID. WSADDR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR USAGE POINTER.
       PROCEDURE DIVISION RETURNING LR.
           ALLOCATE WW RETURNING LR.
           MOVE "MWWW" TO WW.
           GOBACK.
       END METHOD WSADDR.
       END OBJECT.
       END CLASS PB1216K.
*>--- test
*> id: pb1216_recursive_initial_pointer_lifetime
*> rules: [GR-13.18.5.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1216 - pointer lifetime for RECURSIVE (static WS, per-
      *> activation LS) and INITIAL programs. Rules: §2023:13.18.5.4 GR4,
      *> §2023:8.6.5, §2023:8.6.4 as in pb1216_ls_and_cancel_pointer_lifetime;
      *> §2023:8.6.4 also: "An initial item persists while the program is in
      *> active state".  OK  §2023:8.6.4
      *> DERIVATION. RWS-LIVE [WWWW]: a RECURSIVE program's WORKING-
      *>   STORAGE is one static copy, alive until CANCEL. RWS-CANCELLED:
      *>   HANDLED, [....] (storage ended at CANCEL). RWS-AGAIN [WWWW]: a
      *>   pointer taken after the re-activation names the new life.
      *>   INIT-RETURNED: an INITIAL program's item ended at its return:
      *>   HANDLED, [....]. REC-LS-RETURNED: each RECURSIVE activation's
      *>   LOCAL-STORAGE ends at ITS OWN return: the inner activation's
      *>   pointer is dead in the outer (INNER-LS-DEAD [....]), the
      *>   outer's own stays live (OUTER-LS-LIVE [RLRL]), and the pointer
      *>   the outer returned is dead in the main program.
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 W4 PIC X(4) VALUE "....".
       01 DEP2 PIC 9 VALUE 2.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BP SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       D-BP-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           CALL "PB1216RW" RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "RWS-LIVE [" W4 "]"
           CANCEL "PB1216RW"
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "RWS-CANCELLED [" W4 "]"
           CALL "PB1216RW" RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "RWS-AGAIN [" W4 "]"
           CALL "PB1216IN" RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "INIT-RETURNED [" W4 "]"
           CALL "PB1216RL" USING BY CONTENT DEP2 RETURNING P
           SET ADDRESS OF B TO P
           MOVE "...." TO W4
           MOVE B TO W4
           DISPLAY "REC-LS-RETURNED [" W4 "]"
           STOP RUN.
       END PROGRAM PB1216B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216RW RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WV PIC X(4) VALUE "WWWW".
       LINKAGE SECTION.
       01 RP USAGE POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ADDRESS OF WV
           GOBACK.
       END PROGRAM PB1216RW.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216IN INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IV PIC X(4) VALUE "IIII".
       LINKAGE SECTION.
       01 RP USAGE POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ADDRESS OF IV
           GOBACK.
       END PROGRAM PB1216IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1216RL RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LV PIC X(4) VALUE "RLRL".
       01 IP USAGE POINTER.
       01 IB PIC X(4) BASED.
       01 W PIC X(4) VALUE "....".
       01 DEP1 PIC 9 VALUE 1.
       01 OUTER-P USAGE POINTER.
       LINKAGE SECTION.
       01 DEPTH PIC 9.
       01 RP USAGE POINTER.
       PROCEDURE DIVISION USING DEPTH RETURNING RP.
       DECLARATIVES.
       D-BP SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       D-BP-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           SET IP TO ADDRESS OF LV
           IF DEPTH > 1
               CALL "PB1216RL" USING BY CONTENT DEP1 RETURNING OUTER-P
               SET ADDRESS OF IB TO OUTER-P
               MOVE "...." TO W
               MOVE IB TO W
               DISPLAY "INNER-LS-DEAD [" W "]"
               SET ADDRESS OF IB TO IP
               MOVE "...." TO W
               MOVE IB TO W
               DISPLAY "OUTER-LS-LIVE [" W "]"
           END-IF
           SET RP TO IP
           GOBACK.
       END PROGRAM PB1216RL.
*>--- test
*> id: pb1212-based-type-of-class-object
*> rules: [SR-13.18.5.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1212 - ISO 13.18.5.3 SR1: "The subject of the entry shall not be of class object."   cite.py: OK  13.18.5.3 1)  (Syntax rules)
      *> O's description is that of T (13.18.57.4 GR1), a USAGE OBJECT REFERENCE type, so O is of class object and the BASED clause written at the site violates SR1 -
      *> exactly as the direct spelling `01 O USAGE OBJECT REFERENCE BASED.` does.  The screen used to run over the WRITTEN entries only and never saw a TYPE entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1212BASEDTYPEOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF USAGE OBJECT REFERENCE.
       01  O TYPE T BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb1212_composed_entry_class_rules_legal
*> rules: [SR-13.18.5.3-1, SR-13.18.22.3-4, SR-13.18.22.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1212 - the positive twin (compile-only).  13.18.5.3 SR1 bars BASED only from class OBJECT, so `BASED` on an entry whose TYPE is a USAGE POINTER type
      *> (class pointer) is legal; 13.18.22.3 SR4 bars EXTERNAL from class object or pointer, so EXTERNAL on a TYPE of an ordinary group type is legal; and SR5 is satisfied
      *> when the strong type declaration of an EXTERNAL file's record is itself external (IS TYPEDEF STRONG EXTERNAL is not needed here: the file's record uses a WEAK type).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1212COMPOSEDOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W13PPB1212COMPOSEDOK.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  R TYPE WT.
       WORKING-STORAGE SECTION.
       01  WT TYPEDEF.
           05  A PIC X(3).
       01  PT TYPEDEF USAGE POINTER.
       01  P TYPE PT BASED.
       01  G TYPE WT EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
END PROGRAM W13PPB1212COMPOSEDOK.
*>--- test
*> id: pb1213-based-variable-length-group
*> rules: [SR-13.18.5.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1213 — ISO/IEC 1989:2023 §2023:13.18.5.3 SR2: "The subject of the entry shall not be a dynamic-length
      *> elementary item or a variable-length group." G is a variable-length group (§2023:8.5.1.12.1: a dynamic-length
      *> elementary item, D, is subordinate to it). Before the fix it compiled and printed A=ABC D=HELLO, because
      *> the BASED cell had learned to CARRY a dynamic-length leaf and nothing asked the syntax rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1213BV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G BASED.
          05 A PIC X(3).
          05 GS.
             10 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           ALLOCATE G.
           MOVE "ABC" TO A.
           MOVE "HELLO" TO D.
           DISPLAY "A=" A " D=" D.
           STOP RUN.
*>--- test
*> id: pb3129-type-based-variable-length-group
*> rules: [SR-13.18.5.3-2]
*> portable: unverified
*>---
      *> kb/Work PB3129 review R1-1 - ISO 13.18.5.3 SR2: "The subject of the entry shall not be a
      *> dynamic-length elementary item or a variable-length group." 13.18.57.4 GR1 codes the description
      *> of VT "in place of the TYPE clause", so G is a variable-length group (its subordinate D is a
      *> dynamic-length elementary item), exactly as the written spelling of negative
      *> pb1213-based-variable-length-group is. Before the fix this compiled and printed A=ABC D=HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129BV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VT IS TYPEDEF.
          05 A PIC X(3).
          05 D PIC X DYNAMIC LENGTH.
       01 G TYPE VT BASED.
       PROCEDURE DIVISION.
           ALLOCATE G.
           MOVE "ABC" TO A OF G.
           MOVE "HELLO" TO D OF G.
           DISPLAY "A=" A OF G " D=" D OF G.
           STOP RUN.
