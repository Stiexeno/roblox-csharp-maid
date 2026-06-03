/// <summary>
/// Tracks cleanup tasks (Instances, RBXScriptConnections, callbacks, nested Maids)
/// and disposes them in one call. The C# stub gives IntelliSense; the runtime
/// implementation lives in runtime/Maid.luau.
/// </summary>
public class Maid
{
    public Maid() { }

    /// <summary>
    /// Adds a task to be cleaned up later. Accepts an Instance (destroyed),
    /// RBXScriptConnection (disconnected), function/Action (invoked), or a
    /// nested Maid / object with a DoCleaning method (recursed into).
    /// </summary>
    public void GiveTask(object task) { }

    /// <summary>
    /// Snapshots the task list, clears it, then runs each task in insertion
    /// order. Re-entrant: tasks scheduled during cleanup don't fire in this pass.
    /// </summary>
    public void DoCleaning() { }

    /// <summary>
    /// Alias for <see cref="DoCleaning"/>. Lets a Maid be added as a task to a
    /// parent Maid.
    /// </summary>
    public void Destroy() { }
}
