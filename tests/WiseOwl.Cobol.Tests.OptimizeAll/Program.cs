// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Tests.OptimizeAll;

/// <summary>
/// Compiles every method of one assembly to machine code: <c>ASSEMBLY FIRST PROGRESS</c>, from method number FIRST. The file
/// PROGRESS holds the number and the name of the method being compiled, so it names the one that ended the process. The caller sets
/// <c>DOTNET_TieredCompilation=0</c> and <c>DOTNET_ReadyToRun=0</c>, with which the first compilation of a method is the optimized one.
/// </summary>
internal static class Program
{
    private const BindingFlags Declared =
        BindingFlags.DeclaredOnly | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static | BindingFlags.Instance;

    private static int Main(string[] args)
    {
        string path = Path.GetFullPath(args[0]), directory = Path.GetDirectoryName(path)!;
        int first = int.Parse(args[1], CultureInfo.InvariantCulture);
        AssemblyLoadContext.Default.Resolving += (context, name) =>
            Path.Combine(directory, name.Name + ".dll") is var file && File.Exists(file) ? context.LoadFromAssemblyPath(file) : null;

        using var progress = new StreamWriter(args[2]) { AutoFlush = true };
        int number = -1, compiled = 0;
        foreach (Type type in AssemblyLoadContext.Default.LoadFromAssemblyPath(path).GetTypes())
        {
            // An open generic has no one body to compile, and a delegate's methods are the runtime's own.
            if (type.ContainsGenericParameters || type.IsSubclassOf(typeof(Delegate))) continue;
            foreach (MethodBase method in type.GetMethods(Declared).Concat<MethodBase>(type.GetConstructors(Declared)))
            {
                if (method.IsAbstract || method.ContainsGenericParameters || ++number < first) continue;
                progress.BaseStream.SetLength(0);
                progress.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{number} {type.FullName}.{method.Name}"));
                RuntimeHelpers.PrepareMethod(method.MethodHandle);
                compiled++;
            }
        }
        Console.WriteLine(compiled.ToString(CultureInfo.InvariantCulture));
        return 0;
    }
}
