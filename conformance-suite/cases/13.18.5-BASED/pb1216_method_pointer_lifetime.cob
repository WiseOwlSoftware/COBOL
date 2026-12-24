*>--- conformance-case
*> id: pb1216_method_pointer_lifetime
*> rules: [GR-13.18.5.4-4, 2014-GR-13.18.5.3-4]
*> accept: [2002, 2014]
*> requires: [2014-A.3-40, 2014-A.4.11]
*> source-format: free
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
