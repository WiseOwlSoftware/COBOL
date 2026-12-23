*>--- conformance-case
*> id: pb8150-interface-method-and-program
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> The method-name a method prototype of an interface declares is externalized as every method-name is; here a program has it.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. X8150F.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P"
    STOP RUN.
END PROGRAM X8150F.
IDENTIFICATION DIVISION.
INTERFACE-ID. I8150F.
PROCEDURE DIVISION.
METHOD-ID. X8150F.
PROCEDURE DIVISION.
END METHOD X8150F.
END INTERFACE I8150F.
