# Switch the default playback device.
# (Bluetooth earphones sometimes remain as the default device even after being put in the case.)
#   switch_speaker.ps1 -List              : list active playback devices (*: default)
#   switch_speaker.ps1 -Name "*Pebbles*"  : make the matched device default
#   switch_speaker.ps1 -Toggle            : make the next active device default
param(
  [string]$Name,
  [switch]$Toggle,
  [switch]$List
)

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace SpeakerSwitch {
  [StructLayout(LayoutKind.Sequential)]
  struct PropertyKey { public Guid fmtid; public int pid; }

  [StructLayout(LayoutKind.Sequential)]
  struct PropVariant { public ushort vt; public ushort r1, r2, r3; public IntPtr p1; public IntPtr p2; }

  [ComImport, Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IPropertyStore {
    int GetCount(out int c);
    int GetAt(int i, out PropertyKey k);
    int GetValue(ref PropertyKey k, out PropVariant v);
  }

  [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IMMDevice {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int access, out IPropertyStore s);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
    int GetState(out int state);
  }

  [ComImport, Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IMMDeviceCollection {
    int GetCount(out int c);
    int Item(int i, out IMMDevice d);
  }

  [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IMMDeviceEnumerator {
    int EnumAudioEndpoints(int flow, int mask, out IMMDeviceCollection c);
    int GetDefaultAudioEndpoint(int flow, int role, out IMMDevice d);
  }

  [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
  class MMDeviceEnumerator {}

  // undocumented, but widely used to change default device
  [ComImport, Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IPolicyConfig {
    int f1(); int f2(); int f3(); int f4(); int f5();
    int f6(); int f7(); int f8(); int f9(); int f10();
    int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string id, int role);
  }

  [ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")]
  class PolicyConfigClient {}

  public class Speaker {
    const int eRender = 0;
    const int DEVICE_STATE_ACTIVE = 1;

    public string Name;
    public string Id;

    // role: 0=console, 1=multimedia, 2=communications
    public void SetDefault(int role) {
      var p = (IPolicyConfig)new PolicyConfigClient();
      Marshal.ThrowExceptionForHR(p.SetDefaultEndpoint(Id, role));
    }

    public static string GetDefaultId(int role) {
      var en = (IMMDeviceEnumerator)new MMDeviceEnumerator();
      IMMDevice d;
      if (en.GetDefaultAudioEndpoint(eRender, role, out d) != 0) return null;
      string id;
      d.GetId(out id);
      return id;
    }

    public static List<Speaker> GetAll() {
      var list = new List<Speaker>();
      var en = (IMMDeviceEnumerator)new MMDeviceEnumerator();
      IMMDeviceCollection col;
      Marshal.ThrowExceptionForHR(en.EnumAudioEndpoints(eRender, DEVICE_STATE_ACTIVE, out col));
      int n;
      col.GetCount(out n);
      for (int i = 0; i < n; i++) {
        IMMDevice d;
        col.Item(i, out d);
        IPropertyStore ps;
        d.OpenPropertyStore(0, out ps);
        var key = new PropertyKey { fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"), pid = 14 };
        PropVariant v;
        ps.GetValue(ref key, out v);
        string id;
        d.GetId(out id);
        list.Add(new Speaker {
          Name = v.vt == 31 ? Marshal.PtrToStringUni(v.p1) : id,
          Id = id,
        });
      }
      return list;
    }
  }
}
'@

$speakers = [SpeakerSwitch.Speaker]::GetAll()

$defaultId = [SpeakerSwitch.Speaker]::GetDefaultId(1)

if ($List -or -not ($Name -or $Toggle)) {
  $speakers | ForEach-Object { '{0} {1}' -f $(if ($_.Id -eq $defaultId) { '*' } else { ' ' }), $_.Name }
  return
}

if ($Toggle) {
  if ($speakers.Count -eq 0) {
    Write-Error 'no active playback device'
    exit 1
  }
  $ids = @($speakers | ForEach-Object { $_.Id })
  $target = $speakers[([array]::IndexOf($ids, $defaultId) + 1) % $speakers.Count]
} else {
  $targets = @($speakers | Where-Object { $_.Name -like $Name })
  if ($targets.Count -eq 0) {
    Write-Error "device not found: $Name"
    exit 1
  }
  if ($targets.Count -gt 1) {
    Write-Error "multiple devices matched: $(($targets | ForEach-Object { $_.Name }) -join ', ')"
    exit 1
  }
  $target = $targets[0]
}

foreach ($role in 0, 1, 2) { $target.SetDefault($role) }
"switched to: $($target.Name)"
