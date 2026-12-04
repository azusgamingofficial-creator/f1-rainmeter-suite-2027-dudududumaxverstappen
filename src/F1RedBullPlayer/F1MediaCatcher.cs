using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using Windows.Foundation;
using Windows.Media.Control;
using Windows.Storage.Streams;

namespace F1MediaCatcher
{
    internal static class Program
    {
        [DllImport("user32.dll")]
        private static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

        private const byte VK_MEDIA_NEXT_TRACK = 0xB0;
        private const byte VK_MEDIA_PREV_TRACK = 0xB1;
        private const byte VK_MEDIA_PLAY_PAUSE = 0xB3;
        private const uint KEYEVENTF_KEYUP = 0x0002;

        private static string _outDir = ".";
        private static string _lastCoverKey = "";
        private static string _lastCoverFile = "";
        private static int _coverSlot = 0;
        private static string _lastStateHash = "";

        private static T AwaitOp<T>(IAsyncOperation<T> op)
        {
            using (var ev = new ManualResetEventSlim(false))
            {
                op.Completed = delegate { ev.Set(); };
                if (op.Status == AsyncStatus.Started) ev.Wait(4000);
                if (op.Status == AsyncStatus.Completed) return op.GetResults();
                return default(T);
            }
        }

        [STAThread]
        private static int Main(string[] args)
        {
            if (args.Length >= 1 && args[0] == "--cmd" && args.Length >= 2)
            {
                return HandleCommand(args[1]);
            }

            _outDir = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location) ?? ".";
            if (args.Length >= 1 && args[0] != "--once" && Directory.Exists(args[0]))
            {
                _outDir = Path.GetFullPath(args[0]);
            }

            string hash;
            using (var md5 = MD5.Create())
            {
                hash = BitConverter.ToString(md5.ComputeHash(Encoding.UTF8.GetBytes(_outDir.ToLowerInvariant()))).Replace("-", "");
            }

            bool createdNew;
            using (var mutex = new Mutex(true, "Local\\F1MediaCatcher_" + hash, out createdNew))
            {
                if (!createdNew) return 0;

                if (Array.IndexOf(args, "--once") >= 0)
                {
                    PollOnce();
                    return 0;
                }

                RunDaemonLoop();
                return 0;
            }
        }

        private static void SendMediaKey(byte vk)
        {
            keybd_event(vk, 0, 0, UIntPtr.Zero);
            keybd_event(vk, 0, KEYEVENTF_KEYUP, UIntPtr.Zero);
        }

        private static GlobalSystemMediaTransportControlsSession PickBestSession(GlobalSystemMediaTransportControlsSessionManager mgr)
        {
            if (mgr == null) return null;
            try
            {
                var sessions = mgr.GetSessions();
                if (sessions != null)
                {
                    // Prefer any actively playing session (catches Chrome/Firefox/YTM/Echo/Spotify automatically)
                    for (int i = 0; i < sessions.Count; i++)
                    {
                        var s = sessions[i];
                        var pb = s.GetPlaybackInfo();
                        if (pb != null && pb.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing)
                        {
                            return s;
                        }
                    }
                }
            }
            catch { }
            return mgr.GetCurrentSession();
        }

        private static int HandleCommand(string cmd)
        {
            try
            {
                var mgr = AwaitOp(GlobalSystemMediaTransportControlsSessionManager.RequestAsync());
                var sess = PickBestSession(mgr);
                if (sess != null)
                {
                    if (cmd == "playpause" && AwaitOp(sess.TryTogglePlayPauseAsync())) return 0;
                    if (cmd == "next" && AwaitOp(sess.TrySkipNextAsync())) return 0;
                    if (cmd == "prev" && AwaitOp(sess.TrySkipPreviousAsync())) return 0;
                }
            }
            catch { }

            if (cmd == "playpause") SendMediaKey(VK_MEDIA_PLAY_PAUSE);
            else if (cmd == "next") SendMediaKey(VK_MEDIA_NEXT_TRACK);
            else if (cmd == "prev") SendMediaKey(VK_MEDIA_PREV_TRACK);
            return 0;
        }

        private static void RunDaemonLoop()
        {
            int idleCycles = 0;
            int noRmCount = 0;
            while (true)
            {
                try { PollOnce(); } catch { }

                idleCycles++;
                if (idleCycles >= 6)
                {
                    idleCycles = 0;
                    try
                    {
                        if (System.Diagnostics.Process.GetProcessesByName("Rainmeter").Length == 0)
                        {
                            noRmCount++;
                            if (noRmCount >= 3) break;
                        }
                        else
                        {
                            noRmCount = 0;
                        }
                    }
                    catch { }
                }
                Thread.Sleep(750);
            }
        }

        private static string CleanField(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("\r", " ").Replace("\n", " ").Replace("\t", " ").Trim();
        }

        private static string MapSourceName(string appId)
        {
            if (string.IsNullOrEmpty(appId)) return "WEB MEDIA";
            string low = appId.ToLowerInvariant();
            if (low.Contains("chrome")) return "CHROME";
            if (low.Contains("msedge")) return "EDGE";
            if (low.Contains("firefox")) return "FIREFOX";
            if (low.Contains("brave")) return "BRAVE";
            if (low.Contains("opera")) return "OPERA";
            if (low.Contains("spotify")) return "SPOTIFY";
            if (low.Contains("youtube") || low.Contains("ytmusic") || low.Contains("ytmd")) return "YT MUSIC";
            if (low.Contains("echo")) return "ECHO MUSIC";
            if (low.Contains("apple") || low.Contains("itunes")) return "APPLE MUSIC";
            if (low.Contains("vlc")) return "VLC";
            if (low.Contains("foobar")) return "FOOBAR2000";
            string name = Path.GetFileNameWithoutExtension(appId);
            if (name.Length > 14) name = name.Substring(0, 14);
            return name.ToUpperInvariant();
        }

        private static void SafeWriteText(string path, string text)
        {
            string tmp = path + ".tmp";
            File.WriteAllText(tmp, text, new UTF8Encoding(false));
            for (int i = 0; i < 4; i++)
            {
                try
                {
                    if (File.Exists(path)) File.Delete(path);
                    File.Move(tmp, path);
                    return;
                }
                catch { Thread.Sleep(25); }
            }
        }

        private static void PollOnce()
        {
            var mgr = AwaitOp(GlobalSystemMediaTransportControlsSessionManager.RequestAsync());
            var sess = PickBestSession(mgr);

            string title = "";
            string artist = "";
            string album = "";
            string source = "STANDBY";
            string status = "STOPPED";
            long posSec = 0;
            long durSec = 0;
            string coverFile = "";

            if (sess != null)
            {
                source = MapSourceName(sess.SourceAppUserModelId);
                var pb = sess.GetPlaybackInfo();
                if (pb != null)
                {
                    if (pb.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing) status = "PLAYING";
                    else if (pb.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Paused) status = "PAUSED";
                    else status = "STOPPED";
                }

                var props = AwaitOp(sess.TryGetMediaPropertiesAsync());
                if (props != null)
                {
                    title = CleanField(props.Title);
                    artist = CleanField(props.Artist);
                    album = CleanField(props.AlbumTitle);

                    string coverKey = title + "|" + artist + "|" + source;
                    if (props.Thumbnail != null)
                    {
                        string curPath = string.IsNullOrEmpty(_lastCoverFile) ? "" : Path.Combine(_outDir, _lastCoverFile);
                        if (coverKey != _lastCoverKey || string.IsNullOrEmpty(curPath) || !File.Exists(curPath))
                        {
                            try
                            {
                                using (var stream = AwaitOp(props.Thumbnail.OpenReadAsync()))
                                {
                                    uint len = (uint)stream.Size;
                                    if (len > 0 && len < 10485760)
                                    {
                                        using (var dr = new DataReader(stream.GetInputStreamAt(0)))
                                        {
                                            AwaitOp(dr.LoadAsync(len));
                                            byte[] bytes = new byte[len];
                                            dr.ReadBytes(bytes);
                                            using (var ms = new MemoryStream(bytes))
                                            using (var img = Image.FromStream(ms))
                                            using (var sq = new Bitmap(180, 180, PixelFormat.Format32bppArgb))
                                            using (var g = Graphics.FromImage(sq))
                                            {
                                                g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                                                g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.HighQuality;
                                                int side = Math.Min(img.Width, img.Height);
                                                int sx = (img.Width - side) / 2;
                                                int sy = (img.Height - side) / 2;
                                                g.DrawImage(img, new Rectangle(0, 0, 180, 180), new Rectangle(sx, sy, side, side), GraphicsUnit.Pixel);
                                                _coverSlot = (_coverSlot == 0) ? 1 : 0;
                                                string nextName = (_coverSlot == 0) ? "cover_a.png" : "cover_b.png";
                                                string nextPath = Path.Combine(_outDir, nextName);
                                                sq.Save(nextPath, ImageFormat.Png);
                                                _lastCoverFile = nextName;
                                                _lastCoverKey = coverKey;
                                            }
                                        }
                                    }
                                }
                            }
                            catch { }
                        }
                        if (!string.IsNullOrEmpty(_lastCoverFile) && File.Exists(Path.Combine(_outDir, _lastCoverFile)))
                        {
                            coverFile = _lastCoverFile;
                        }
                    }
                }

                try
                {
                    var tl = sess.GetTimelineProperties();
                    if (tl != null)
                    {
                        durSec = Math.Max(0, (long)tl.EndTime.TotalSeconds);
                        posSec = Math.Max(0, (long)tl.Position.TotalSeconds);
                        if (status == "PLAYING" && tl.LastUpdatedTime != DateTimeOffset.MinValue)
                        {
                            double elapsed = (DateTimeOffset.UtcNow - tl.LastUpdatedTime.ToUniversalTime()).TotalSeconds;
                            if (elapsed > 0 && elapsed < 3600) posSec += (long)elapsed;
                        }
                        if (durSec > 0 && posSec > durSec) posSec = durSec;
                    }
                }
                catch { }
            }

            if (string.IsNullOrEmpty(title))
            {
                status = "IDLE";
                coverFile = "";
            }

            string payload = string.Join("\n", new string[] {
                "STATUS=" + status,
                "SOURCE=" + source,
                "TITLE=" + title,
                "ARTIST=" + artist,
                "ALBUM=" + album,
                "POS=" + posSec.ToString(),
                "DUR=" + durSec.ToString(),
                "COVER_FILE=" + coverFile
            }) + "\n";

            if (payload != _lastStateHash)
            {
                SafeWriteText(Path.Combine(_outDir, "media_state.txt"), payload);
                _lastStateHash = payload;
            }
        }
    }
}
