      *>--- conformance-case
      *> id: pb7686_base_interfaces
      *> rules: [2002-GR-16.1-p1, 2002-SR-12.2.7.2-9, 2002-GR-11.7.3-2,
      *>    2014-GR-16.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7686. §2002:16.1: "The interface
      *> BaseFactoryInterface specifies the factory interface of the
      *> BASE class, and the interface BaseInterface specifies the
      *> object interface of the BASE class.", and BASE "shall be
      *> described with an IMPLEMENTS clause that references the
      *> interface defined here". The program names both in its
      *> REPOSITORY paragraph (§2002:12.2.7.2 SR9), one by its AS
      *> phrase, and defines neither.
      *>
      *> Derived. An object of CLX, which inherits BASE, implements
      *> BaseInterface (§2002:11.7.3 GR2c), and CLX's factory object
      *> implements BaseFactoryInterface: each SET is legal and the
      *> references are equal. FactoryObject through B gives CLX's
      *> factory object; New through F creates a CLX, whose SHOW runs
      *> through a universal reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "A".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOW " V.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CLX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLX
           INTERFACE BaseInterface
           INTERFACE BFI AS "BaseFactoryInterface".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CLX.
       01 B USAGE OBJECT REFERENCE BaseInterface.
       01 F USAGE OBJECT REFERENCE BFI.
       01 U USAGE OBJECT REFERENCE.
       01 G USAGE OBJECT REFERENCE FACTORY OF CLX.
       PROCEDURE DIVISION.
           INVOKE CLX "New" RETURNING O
           SET B TO O
           IF B = O DISPLAY "SAME" END-IF
           INVOKE B "FactoryObject" RETURNING U
           SET G TO CLX
           IF U = G DISPLAY "FACTORY" END-IF
           SET F TO G
           IF F = G DISPLAY "SAME FACTORY" END-IF
           INVOKE F "New" RETURNING U
           INVOKE U "SHOW"
           SET F TO CLX
           STOP RUN.
       END PROGRAM BIMAIN.
