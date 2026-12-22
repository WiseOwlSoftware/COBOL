      *>--- conformance-case
      *> id: method_directly_in_class_refused
      *> rules: [GR-10.4-p2]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:10.4 p2 (GR-10.4-p2): "The factory
      *> definition and instance definition in a class definition are
      *> directly contained within that class definition. The methods
      *> within a factory definition or an instance definition are
      *> directly contained within that factory definition or instance
      *> definition, respectively."
      *> The one violation is METHOD-ID. M. directly in the class
      *> definition: methods are contained in factory or instance
      *> definitions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12D.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S12D.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12DC.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END CLASS S12DC.
