# Reports whether Windows and the GPU driver allow a quad-buffer (DXGI stereo)
# swap chain, which Stereo3D's Direct3D11 method needs. Run on the target PC:
#   powershell -ExecutionPolicy Bypass -File check-stereo.ps1
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StereoCheck {
    [DllImport("dxgi.dll")] static extern int CreateDXGIFactory1(ref Guid riid, out IntPtr f);
    [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int QI(IntPtr self, ref Guid iid, out IntPtr o);
    [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int BoolFn(IntPtr self);
    [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate uint Rel(IntPtr self);
    static T Fn<T>(IntPtr obj, int slot) {
        return (T)(object)Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(obj), slot * IntPtr.Size), typeof(T));
    }
    public static string Run() {
        Guid g1 = new Guid("770aae78-f26f-4dba-a829-253c83d1b387"); // IDXGIFactory1
        Guid g2 = new Guid("50c83a1c-e072-4c48-87b0-3630fa36a6d0"); // IDXGIFactory2
        IntPtr f1, f2;
        int hr = CreateDXGIFactory1(ref g1, out f1);
        if (hr != 0) return "CreateDXGIFactory1 failed: 0x" + hr.ToString("X8");
        hr = Fn<QI>(f1, 0)(f1, ref g2, out f2);
        if (hr != 0) { Fn<Rel>(f1, 2)(f1); return "IDXGIFactory2 not available (needs Windows 8+): 0x" + hr.ToString("X8"); }
        // IDXGIFactory2::IsWindowedStereoEnabled is vtable slot 14 (IUnknown 3 + IDXGIObject 4 + IDXGIFactory 5 + IDXGIFactory1 2).
        bool on = Fn<BoolFn>(f2, 14)(f2) != 0;
        Fn<Rel>(f2, 2)(f2); Fn<Rel>(f1, 2)(f1);
        return on ? "STEREO ON: quad-buffer swap chains are allowed."
                  : "STEREO OFF: no quad-buffer swap chain on this PC (driver stereo off, no stereo display, or a GPU that does not offer it).";
    }
}
'@
Get-CimInstance Win32_VideoController | ForEach-Object { "GPU: $($_.Name)  driver $($_.DriverVersion)" }
[StereoCheck]::Run()
