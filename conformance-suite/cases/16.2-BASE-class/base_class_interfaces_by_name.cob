      *>--- conformance-case
      *> id: base_class_interfaces_by_name
      *> rules: [GR-16.2-p1, GR-16.2.2.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:16.2 p1 (GR-16.2-p1): "The following is
      *> the specification of the formal interfaces that are supported
      *> by the standard BASE class. The interface BaseFactoryInterface
      *> specifies the factory interface of the BASE class, and the
      *> interface BaseInterface specifies the object interface of the
      *> BASE class."
      *> BaseInterface and BaseFactoryInterface are named in the
      *> REPOSITORY, and a BASE subclass object and factory object are
      *> used through them. The printed 2023 text heads one interface
      *> "Interface-id. Interface."; the name is BaseInterface (p1;
      *> INTERFACE is a reserved word, 8.9).
      *> X is described with the class BASE and holds the object of CLX:
      *> FactoryObject "determines the class of the object and returns a
      *> reference to the factory object associated with that class"
      *> (§2023:16.2.2.2 GR1), which is the factory object of CLX and
      *> not that of BASE.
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
           CLASS BASE
           CLASS CLX
           INTERFACE BaseInterface
           INTERFACE BFI AS "BaseFactoryInterface".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CLX.
       01 B USAGE OBJECT REFERENCE BaseInterface.
       01 F USAGE OBJECT REFERENCE BFI.
       01 X USAGE OBJECT REFERENCE BASE.
       01 U USAGE OBJECT REFERENCE.
       01 G USAGE OBJECT REFERENCE FACTORY OF CLX.
       PROCEDURE DIVISION.
           INVOKE CLX "New" RETURNING O
           SET B TO O
           IF B = O DISPLAY "SAME" END-IF
           INVOKE B "FactoryObject" RETURNING U
           SET G TO CLX
           IF U = G DISPLAY "FACTORY" END-IF
           SET X TO O
           SET U TO NULL
           INVOKE X "FactoryObject" RETURNING U
           IF U = G
               DISPLAY "CLASS OF THE OBJECT"
           ELSE
               DISPLAY "CLASS OF THE REFERENCE"
           END-IF
           SET F TO G
           IF F = G DISPLAY "SAME FACTORY" END-IF
           INVOKE F "New" RETURNING U
           INVOKE U "SHOW"
           SET F TO CLX
           STOP RUN.
       END PROGRAM BIMAIN.
