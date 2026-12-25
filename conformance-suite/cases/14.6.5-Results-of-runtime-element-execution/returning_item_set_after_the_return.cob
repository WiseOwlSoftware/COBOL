      *>--- conformance-case
      *> id: returning_item_set_after_the_return
      *> rules: [GR-14.6.5-p2, 2014-GR-14.6.5-p2, 2002-GR-14.5.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.5 (§2014:14.6.5, §2002:14.5.5): "The result becomes
      *> available to the activating element after the activated
      *> element returns".
      *> The activated element sees the item that receives the result:
      *> the program has W as an external record, the method gets it by
      *> reference. It moves the result to its returning item and shows
      *> W, which still has its old content. After the return W has the
      *> result: for a program and for a method.
      *> Fails if the returning item of the CALL or INVOKE statement is
      *> the storage of the returning item of the activated element:
      *> then the new value is there before the return.
       IDENTIFICATION DIVISION.
       CLASS-ID. RETAFTC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       MAIN-P.
           MOVE "MNEW" TO R.
           DISPLAY "IN THE METHOD " P.
       END METHOD GIVE.
       END OBJECT.
       END CLASS RETAFTC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETAFTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RETAFTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) IS EXTERNAL.
       01  OBJ USAGE OBJECT REFERENCE RETAFTC.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "OLD1" TO W.
           CALL "RETAFTS" RETURNING W.
           DISPLAY "AFTER THE CALL " W.
           INVOKE RETAFTC "NEW" RETURNING OBJ.
           MOVE "OLD2" TO W.
           INVOKE OBJ "GIVE" USING W RETURNING W.
           DISPLAY "AFTER THE INVOKE " W.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETAFTS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) IS EXTERNAL.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "PNEW" TO R.
           DISPLAY "IN THE PROGRAM " W.
           EXIT PROGRAM.
       END PROGRAM RETAFTS.
       END PROGRAM RETAFTER.
