// Type signatures for the Maid plugin. The C# bodies never execute —
// the actual implementation lives in ../runtime/Maid.luau. The compiler
// reads this file so user code that does `new Maid()` typechecks and
// gets routed to the Lua module on emit.
public class Maid
{
    public Maid() { }
    public void GiveTask(object task) { }
    public void DoCleaning() { }
    public void Destroy() { }
}
