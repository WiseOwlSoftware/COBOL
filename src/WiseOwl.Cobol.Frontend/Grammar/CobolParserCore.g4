// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

// The compilation group: "A structured compilation group consists of zero, one, or more compilation
// units" (§2023:10.1). This grammar holds that skeleton (the group, the program unit and its nested programs,
// the END PROGRAM marker; the class and interface shells are CobolOO.g4's) and the import list, and nothing else:
// every other rule lives in the fragment of the clause or
// statement whose general format defines it, the divisions in CobolIdentification, CobolEnvironment, CobolData
// and CobolProcedure, each facility in its own. No rule name is defined in two grammar files
// (GrammarRuleUniquenessDriftTests), so the import order decides nothing.

parser grammar CobolParserCore;

options {
    tokenVocab = CobolLexer;
    superClass = CobolParserCoreBase;
}

// Virtual token: ZERO rewritten to ZERO_ARITH by token rewriter when
// adjacent to arithmetic operators. Keeps ZERO and ZERO_ARITH in
// completely disjoint grammar rules: zero ambiguity.
// Virtual token: EMBEDDED_BLOCK, an embedded precompiler block (EXEC ... END-EXEC) EmbeddedBlockReading made one
// token before the parse: see embeddedBlockStatement.
// Virtual token: PERFORM_INLINE, a PERFORM the inline format alone may take, its reserved word being no procedure-name
// (InlinePerformReading): see performStatement.
// Virtual token: EXIT_PERFORM, the PERFORM of an EXIT PERFORM statement (ExitPerformRewriter): see exitStatement. No lexer rule emits any of these tokens.
// Virtual tokens: DISPLAY_POSITIONED and ACCEPT_POSITIONED, the verb of the vendors' statement at a screen position (PositionedStatementReading): see displayStatement and acceptStatement.
tokens { ZERO_ARITH, EMBEDDED_BLOCK, PERFORM_INLINE, EXIT_PERFORM, DISPLAY_POSITIONED, ACCEPT_POSITIONED }

import CobolIdentification, CobolEnvironment, CobolData, CobolProcedure, CobolExpressions, CobolReportWriter, CobolIO,
       CobolControlFlow, CobolOO, CobolScreen, CobolValidation, CobolCommunication, CobolWords;

// ==========================================
// Context-sensitive keywords
// ==========================================
// The cobolWord rule (tokens that have special meaning in specific contexts but are NOT COBOL-85 reserved
// words, so they may also appear as user-defined names) is generated into the imported grammar
// Grammar/Core/CobolWords.g4 from tests/version-matrix/cobol-words.json (the nameSlot=true rows) by
// scripts/gen-cobol-words.ps1. It is single-sourced with the lexer
// subscript-trigger set (Parsing/CobolLexerWordSet.g.cs) and cross-checked by CobolWordsDriftTests, so this rule,
// that token set and the §2023:8.9 ReservedWords table cannot silently desync. Do not add the rule here:
// edit cobol-words.json and re-run the generator.

// --- top level ---
// The source text is the compilation group and each alternative one compilation unit (§2023:3.40, §2023:3.41).
compilationGroup
    : (programUnit | classDefinition | interfaceDefinition)* EOF   // OO/2002 rules live in Core/CobolOO.g4; introduction-gated post-bind by OoConstructGate.CheckClassDefinition / OoConstructGate.CheckInterfaceDefinition
    ;

programUnit
    : identificationDivision
      environmentDivision?
      dataDivision?
      procedureDivision?
      nestedProgram*
      endProgramHeader?
    ;

nestedProgram
    : identificationDivision
      environmentDivision?
      dataDivision?
      procedureDivision?
      nestedProgram*
      endProgramHeader
    ;

endProgramHeader
    : END (PROGRAM | FUNCTION) refProgramName1=programName DOT
    ;
