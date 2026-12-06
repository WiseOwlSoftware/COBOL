namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE one way the test harness reads a child process's redirected stream: on a thread of its own, never on the thread
/// pool (kb/Work PB6641).
/// <para>
/// A child that writes more than a pipe holds (a few KiB on Windows) blocks in its write until the parent reads. A read
/// that waits for a pool thread (<c>ReadAsync</c>'s continuation, <c>ReadToEndAsync</c>, <c>BeginOutputReadLine</c>'s
/// callbacks, <c>Task.Run</c> of a read loop) cannot read while the pool is starved, and a test host starves it: tests run in
/// parallel and block their pool threads synchronously, many of them on ONE shared observation (<c>TrackedTree.List()</c>'s
/// <c>Lazy</c>). The child then sits in its write using no processor time, never exits, and is killed at its budget; every
/// test waiting on it fails as a non-observation. That was the `git ls-files -z` hang of gate runs 000002-20261202T140035Z
/// (RepoDrift, 56 tests) and train 20261202T173939Z (Unit, 22 tests). A scratch program reproduced it: with 3,000 pool
/// blockers queued first, the pool-read `git ls-files -z` had not exited after 30 s and had read 0 characters; read on its
/// own thread it exited in 47 ms with all 3,669,919.
/// </para>
/// </summary>
internal static class StreamPump
{
    /// <summary>Run <paramref name="pump"/> (a synchronous read loop over one stream) on a new background thread named
    /// <paramref name="name"/>. The task completes when the loop returns and faults with what it threw; nothing in it waits
    /// for the thread pool.</summary>
    public static Task Run(Action pump, string name)
    {
        var done = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var thread = new Thread(() =>
        {
            try
            {
                pump();
                done.SetResult();
            }
            catch (Exception e)
            {
                done.SetException(e);
            }
        })
        { IsBackground = true, Name = name };
        thread.Start();
        return done.Task;
    }

    /// <summary>Read <paramref name="reader"/> to its end on a thread of its own, appending each block to
    /// <paramref name="into"/> under its lock, so a reader of <paramref name="into"/> sees what has arrived while the child
    /// still writes.</summary>
    public static Task Into(TextReader reader, System.Text.StringBuilder into, string name) => Run(() =>
    {
        char[] buffer = new char[8192];
        int read;
        while ((read = reader.Read(buffer, 0, buffer.Length)) > 0)
            lock (into) into.Append(buffer, 0, read);
    }, name);
}
