#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#ifdef _WIN32
#include <windows.h>
#include <shellapi.h>
#else
#include <spawn.h>
#include <sys/stat.h>
#include <unistd.h>
#include <cstdio>
extern char **environ;
#endif

#ifndef ADRES
#define ADRES "https://api.etimokart.com.tr"
#endif

static std::string adres()
{
    const char *e = std::getenv("ETIMOKART_ADRES");
    std::string a = e && *e ? e : ADRES;
    bool gecerli = a.rfind("https://", 0) == 0 || a.rfind("http://", 0) == 0;
    for (unsigned char c : a)
        if (c <= ' ' || c == '"' || c >= 127)
            gecerli = false;
    return gecerli ? a : std::string(ADRES);
}

#ifdef _WIN32

static std::wstring genis(const std::string &s)
{
    return std::wstring(s.begin(), s.end());
}

static std::wstring ortam(const wchar_t *ad)
{
    wchar_t b[MAX_PATH];
    DWORD n = GetEnvironmentVariableW(ad, b, MAX_PATH);
    return n && n < MAX_PATH ? std::wstring(b, n) : std::wstring();
}

static std::wstring tarayici()
{
    const wchar_t *kokler[] = {L"ProgramFiles(x86)", L"ProgramFiles", L"ProgramW6432", L"LOCALAPPDATA"};
    const wchar_t *yollar[] = {L"\\Microsoft\\Edge\\Application\\msedge.exe", L"\\Google\\Chrome\\Application\\chrome.exe",
                               L"\\BraveSoftware\\Brave-Browser\\Application\\brave.exe", L"\\Chromium\\Application\\chrome.exe"};
    for (auto yol : yollar)
        for (auto kok : kokler) {
            std::wstring k = ortam(kok);
            if (!k.empty() && GetFileAttributesW((k + yol).c_str()) != INVALID_FILE_ATTRIBUTES)
                return k + yol;
        }
    return L"";
}

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR komut, int)
{
    std::wstring url = genis(adres()), t = tarayici();
    if (wcsstr(komut, L"--dene"))
        return url.empty() ? 1 : 0;
    if (!t.empty()) {
        std::wstring satir = L"\"" + t + L"\" \"--app=" + url + L"\" \"--user-data-dir=" + ortam(L"LOCALAPPDATA") +
                             L"\\Etimokart\\profil\" --no-first-run --no-default-browser-check --window-size=1180,820";
        std::vector<wchar_t> b(satir.begin(), satir.end());
        b.push_back(0);
        STARTUPINFOW si = {sizeof(si)};
        PROCESS_INFORMATION pi = {};
        if (CreateProcessW(t.c_str(), b.data(), nullptr, nullptr, FALSE, 0, nullptr, nullptr, &si, &pi)) {
            CloseHandle(pi.hThread);
            CloseHandle(pi.hProcess);
            return 0;
        }
    }
    if (reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"open", url.c_str(), nullptr, nullptr, SW_SHOWNORMAL)) > 32)
        return 0;
    MessageBoxW(nullptr, (L"Taray\u0131c\u0131 a\u00e7\u0131lamad\u0131. Bu adresi elle a\u00e7\u0131n:\n" + url).c_str(), L"Etimokart", MB_ICONERROR);
    return 1;
}

#else

static bool calisir(const std::string &y)
{
    struct stat s;
    return stat(y.c_str(), &s) == 0 && S_ISREG(s.st_mode) && access(y.c_str(), X_OK) == 0;
}

static std::string tarayici()
{
#ifdef __APPLE__
    const char *adlar[] = {"Google Chrome", "Microsoft Edge", "Brave Browser", "Chromium"};
    const char *ev = std::getenv("HOME");
    for (const std::string &kok : {std::string("/Applications/"), std::string(ev ? ev : "") + "/Applications/"})
        for (auto ad : adlar) {
            std::string y = kok + ad + ".app/Contents/MacOS/" + ad;
            if (calisir(y))
                return y;
        }
#else
    const char *adlar[] = {"chromium", "chromium-browser", "google-chrome-stable", "google-chrome", "microsoft-edge", "brave-browser"};
    const char *p = std::getenv("PATH");
    std::string yol = p ? p : "/usr/local/bin:/usr/bin:/bin";
    for (auto ad : adlar)
        for (size_t b = 0, s; b <= yol.size(); b = s + 1) {
            s = yol.find(':', b);
            if (s == std::string::npos)
                s = yol.size();
            std::string y = yol.substr(b, s - b) + "/" + ad;
            if (calisir(y))
                return y;
        }
#endif
    return "";
}

static int baslat(const std::vector<std::string> &a)
{
    std::vector<char *> v;
    for (auto &s : a)
        v.push_back(const_cast<char *>(s.c_str()));
    v.push_back(nullptr);
    pid_t pid;
    return posix_spawn(&pid, v[0], nullptr, nullptr, v.data(), environ);
}

int main(int n, char **a)
{
    std::string url = adres(), t = tarayici();
    if (n > 1 && std::strcmp(a[1], "--dene") == 0) {
        std::printf("%s\n%s\n", url.c_str(), t.empty() ? "varsayilan tarayici" : t.c_str());
        return 0;
    }
    if (!t.empty()) {
        std::vector<std::string> arg = {t, "--app=" + url, "--no-first-run", "--no-default-browser-check", "--window-size=1180,820"};
        const char *ev = std::getenv("HOME");
        if (ev && t.rfind("/snap/", 0) != 0)
            arg.push_back(std::string("--user-data-dir=") + ev + "/.etimokart");
        if (baslat(arg) == 0)
            return 0;
    }
#ifdef __APPLE__
    const char *ac = "/usr/bin/open";
#else
    const char *ac = "/usr/bin/xdg-open";
#endif
    if (calisir(ac) && baslat({ac, url}) == 0)
        return 0;
    std::fprintf(stderr, "Tarayici bulunamadi. Bu adresi elle acin: %s\n", url.c_str());
    return 1;
}

#endif
