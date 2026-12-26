// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>⛔ A FILE OF THE COMPILER'S OWN DEPLOYMENT IS MISSING OR NOT WHOLE: the runtime a program is compiled against
/// and deployed with, or a framework reference assembly (<see cref="AssemblyPackager.RuntimePath"/>,
/// <see cref="AssemblyPackager.ReferenceAssemblyPaths"/>). Its message is the one diagnostic of the fault: the file, what is
/// wrong with it, how such a file comes about and what replaces it. Neither the COBOL source nor the compiler's code is at
/// fault, so the command line reports it as itself (exit status 72), not as an internal compiler error, and no compile reads
/// the file, which would bury the cause under errors of every name the file defines.</summary>
public sealed class CompilerDeploymentException(string message) : InvalidOperationException(message);
