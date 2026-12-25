      *>--- conformance-case
      *> id: 2014-SR-11_3_2-3
      *> rules: [2002-SR-11.2.2-3, 2014-SR-11.3.2-3, SR-11.3.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_3_2-3-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.3.2 SR3 (§2002:11.2.2 SR3, §2023:11.3.3 SR3):
      *> "Class-name-2 shall not be the name of the class declared by
      *> this class definition." The class names itself as the second
      *> name of its INHERITS clause. Fails if only the first name is
      *> compared with the name of the class. The control names another
      *> class there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G23M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM G23M.
       IDENTIFICATION DIVISION.
       CLASS-ID. G23A.
       END CLASS G23A.
       IDENTIFICATION DIVISION.
       CLASS-ID. G23B.
       END CLASS G23B.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. G23C INHERITS FROM G23A G23C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G23A
           CLASS G23B
           CLASS G23C.
       END CLASS G23C.
