      *>--- conformance-case
      *> id: 2014-SR-11_4_2-2
      *> rules: [2014-SR-11.4.2-2, 2002-SR-11.3.2-2, SR-11.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory_implements_two_interfaces
      *> source-format: fixed
      *>---
      *> §2014:11.4.2 SR2 (§2002:11.3.2 SR2, §2023:11.4.3 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the factory interface of this class conforms to all
      *> implemented interfaces". The factory implements two interfaces.
      *> It has the method PI of the first and no method PJ, the
      *> prototype of the second, so it conforms to one of them and not
      *> to all.
      *> Fails if the marked line is accepted in silence: if a compiler
      *> checks one implemented interface, or is content with a method
      *> for any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G42I.
       PROCEDURE DIVISION.
       METHOD-ID. PI.
       PROCEDURE DIVISION.
       END METHOD PI.
       END INTERFACE G42I.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G42J.
       PROCEDURE DIVISION.
       METHOD-ID. PJ.
       PROCEDURE DIVISION.
       END METHOD PJ.
       END INTERFACE G42J.
       IDENTIFICATION DIVISION.
       CLASS-ID. G42C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G42I
           INTERFACE G42J.
<<     FACTORY. IMPLEMENTS G42I G42J.
       PROCEDURE DIVISION.
       METHOD-ID. PI.
       PROCEDURE DIVISION.
           DISPLAY "PI".
       END METHOD PI.
       END FACTORY.
       END CLASS G42C.
