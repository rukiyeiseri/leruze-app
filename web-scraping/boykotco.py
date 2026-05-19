import json
import csv
import time
import sys
import os
from collections import Counter

from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import (
    TimeoutException, NoSuchElementException, WebDriverException
)
from webdriver_manager.chrome import ChromeDriverManager

ILERLEME_DOSYA = "ilerleme_kayit.json"
CIKTI_JSON     = "boykot_firmalar.json"
CIKTI_CSV      = "boykot_firmalar.csv"
ELEM_TIMEOUT   = 12

KATEGORILER = [
    {"ad": "Otomotiv",        "url": "https://www.boykot.co/c/otomotiv-1"},
    {"ad": "Giyim - Tekstil", "url": "https://www.boykot.co/c/giyim-2"},
    {"ad": "Kahve",           "url": "https://www.boykot.co/c/kahve-3"},
    {"ad": "İşletme",         "url": "https://www.boykot.co/c/isletme-4"},
    {"ad": "Kozmetik",        "url": "https://www.boykot.co/c/kozmetik-5"},
    {"ad": "İçecek",          "url": "https://www.boykot.co/c/icecek-6"},
    {"ad": "Enerji",          "url": "https://www.boykot.co/c/enerji-7"},
    {"ad": "Medya / Eğlence", "url": "https://www.boykot.co/c/medya-eglence-8"},
    {"ad": "Moda",            "url": "https://www.boykot.co/c/moda-9"},
    {"ad": "Finans",          "url": "https://www.boykot.co/c/finans-10"},
    {"ad": "Gıda",            "url": "https://www.boykot.co/c/yiyecek-11"},
    {"ad": "Sağlık",          "url": "https://www.boykot.co/c/saglik-12"},
    {"ad": "Temizlik",        "url": "https://www.boykot.co/c/temizlik-urunleri-13"},
    {"ad": "Sigorta",         "url": "https://www.boykot.co/c/sigorta-14"},
    {"ad": "Lüks",            "url": "https://www.boykot.co/c/luks-15"},
    {"ad": "Üretici Firma",   "url": "https://www.boykot.co/c/uretici-firma-16"},
    {"ad": "İlaç",            "url": "https://www.boykot.co/c/ilaclar-17"},
    {"ad": "Süpermarket",     "url": "https://www.boykot.co/c/supermarket-19"},
    {"ad": "Teknoloji",       "url": "https://www.boykot.co/c/teknoloji-20"},
    {"ad": "Kişisel Bakım",   "url": "https://www.boykot.co/c/kisisel-bakim-25"},
    {"ad": "Konaklama",       "url": "https://www.boykot.co/c/konaklama-26"},
    {"ad": "Oyuncak",         "url": "https://www.boykot.co/c/oyuncak-27"},
    {"ad": "Hurma",           "url": "https://www.boykot.co/c/hurma-28"},
    {"ad": "Kırtasiye",       "url": "https://www.boykot.co/c/kirtasiye-29"},
]

ALANLAR = ["kategori", "firma_adi", "firma_url", "gorsel_url", "kisa_aciklama", "neden"]


def driver_olustur(headless: bool = True) -> webdriver.Chrome:
    options = Options()
    options.page_load_strategy = "none"
    if headless:
        options.add_argument("--headless=new")
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
    options.add_argument("--window-size=1920,1080")
    options.add_argument("--lang=tr-TR")
    options.add_argument(
        "--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"
    )
    options.add_experimental_option("excludeSwitches", ["enable-automation"])
    options.add_experimental_option("useAutomationExtension", False)
    service = Service(ChromeDriverManager().install())
    driver  = webdriver.Chrome(service=service, options=options)
    driver.set_script_timeout(20)
    driver.execute_cdp_cmd(
        "Page.addScriptToEvaluateOnNewDocument",
        {"source": "Object.defineProperty(navigator, 'webdriver', {get: () => undefined})"}
    )
    return driver


def driver_saglikli_mi(driver) -> bool:
    try:
        _ = driver.current_url
        return True
    except Exception:
        return False


def guvenli_get(driver, url: str, headless: bool):
    for deneme in range(3):
        try:
            if not driver_saglikli_mi(driver):
                print("\n  [↺ driver yeniden başlatılıyor]", flush=True)
                try:
                    driver.quit()
                except Exception:
                    pass
                time.sleep(2)
                driver = driver_olustur(headless)
            driver.get(url)
            return driver
        except WebDriverException as e:
            print(f"\n  [DRIVER HATA] {type(e)._name_} deneme {deneme+1}/3", flush=True)
            try:
                driver.quit()
            except Exception:
                pass
            time.sleep(3)
            driver = driver_olustur(headless)
    print(f"  [ATLA] {url}", flush=True)
    return driver


def bekle_ve_durdur(driver, css_selector: str, timeout: int = ELEM_TIMEOUT):
    try:
        WebDriverWait(driver, timeout).until(
            EC.presence_of_element_located((By.CSS_SELECTOR, css_selector))
        )
    except TimeoutException:
        pass
    finally:
        try:
            driver.execute_script("window.stop();")
        except Exception:
            pass


def sayfayi_kaydir(driver):
    try:
        toplam = driver.execute_script("return document.body.scrollHeight")
        pos = 0
        while pos < toplam:
            pos += 500
            driver.execute_script(f"window.scrollTo(0, {pos});")
            time.sleep(0.08)
        driver.execute_script("window.scrollTo(0, 0);")
        time.sleep(0.2)
    except Exception:
        pass


def gorsel_al(img) -> str:
    for attr in ["data-src", "data-lazy-src", "data-original", "data-lazy", "src"]:
        try:
            v = (img.get_attribute(attr) or "").strip()
            if v and not v.startswith("data:") and v not in ("#", "/", ""):
                return v
        except Exception:
            continue
    return ""


def detay_cek(driver) -> str:
    """Detay sayfasından sadece neden metnini döndürür."""
    neden = ""
    try:
        bekle_ve_durdur(driver, "h2", timeout=ELEM_TIMEOUT)
        time.sleep(0.3)

        try:
            for h2 in driver.find_elements(By.TAG_NAME, "h2"):
                if any(k in h2.text for k in ["srail", "destek", "Neden", "eden"]):
                    p = driver.execute_script("""
                        var n = arguments[0].nextElementSibling;
                        while (n) {
                            if (n.tagName === 'P') return n;
                            if (n.tagName === 'HR' || /^H[1-6]$/.test(n.tagName)) break;
                            n = n.nextElementSibling;
                        }
                        return null;
                    """, h2)
                    if p:
                        t = p.text.strip()
                        if len(t) > 10:
                            neden = t
                            break
        except Exception:
            pass

        if not neden:
            try:
                adaylar = [
                    p.text.strip()
                    for p in driver.find_elements(By.TAG_NAME, "p")
                    if len(p.text.strip()) >= 30
                    and "WhatsApp" not in p.text
                    and "boykot.co" not in p.text.lower()
                    and "paylaş" not in p.text.lower()
                ]
                if adaylar:
                    neden = max(adaylar, key=len)
            except Exception:
                pass

    except Exception as e:
        print(f" [{type(e)._name_}]", end="", flush=True)

    return neden


def kategori_cek(driver, kategori: dict) -> list:
    bekle_ve_durdur(driver, "a[href*='/d/']", timeout=ELEM_TIMEOUT)
    sayfayi_kaydir(driver)

    firmalar  = []
    seen_urls = set()

    try:
        linkler = driver.find_elements(By.CSS_SELECTOR, "a[href*='/d/']")
    except Exception:
        return firmalar

    for a in linkler:
        try:
            adi  = a.text.strip()
            href = a.get_attribute("href") or ""
            if not adi or adi.lower() in ("neden?", "detay", "incele", ""):
                continue
            if "/d/" not in href or href in seen_urls:
                continue
            seen_urls.add(href)

            kart = driver.execute_script("""
                var el = arguments[0];
                for (var i = 0; i < 8; i++) {
                    el = el.parentElement;
                    if (!el) return null;
                    var t = el.tagName.toLowerCase(), c = el.className || '';
                    if (t==='li'||t==='tr') return el;
                    if (t==='div'&&(c.includes('card')||c.includes('item')||
                        c.includes('row')||c.includes('col-')||
                        c.includes('brand')||c.includes('firma'))) return el;
                }
                return arguments[0].parentElement;
            """, a)

            gorsel = kisa = ""
            if kart:
                for img in kart.find_elements(By.TAG_NAME, "img"):
                    g = gorsel_al(img)
                    if g:
                        gorsel = g
                        break
                for tag in ("p", "small", "span"):
                    try:
                        el = kart.find_element(By.TAG_NAME, tag)
                        t  = el.text.strip()
                        if t and t != adi and len(t) >= 5:
                            kisa = t
                            break
                    except Exception:
                        continue

            firmalar.append({
                "kategori":      kategori["ad"],
                "firma_adi":     adi,
                "firma_url":     href,
                "gorsel_url":    gorsel,
                "kisa_aciklama": kisa,
                "neden":         "",
            })
        except Exception:
            continue

    return firmalar


def ilerleme_yukle() -> dict:
    if os.path.exists(ILERLEME_DOSYA):
        try:
            with open(ILERLEME_DOSYA, "r", encoding="utf-8") as f:
                d = json.load(f)
                print(f"⚡ Kaldığı yerden devam: "
                      f"{len(d.get('tamamlanan_kategoriler',[]))} kategori, "
                      f"{len(d.get('firmalar',[]))} firma yüklü.")
                return d
        except Exception:
            pass
    return {"tamamlanan_kategoriler": [], "firmalar": [], "detay_tamamlanan": []}


def ilerleme_kaydet(durum: dict):
    with open(ILERLEME_DOSYA, "w", encoding="utf-8") as f:
        json.dump(durum, f, ensure_ascii=False)


def kaydet(firmalar: list):
    with open(CIKTI_JSON, "w", encoding="utf-8") as f:
        json.dump(firmalar, f, ensure_ascii=False, indent=2)
    print(f"\n {CIKTI_JSON} ({len(firmalar)} firma)")
    with open(CIKTI_CSV, "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=ALANLAR)
        w.writeheader()
        w.writerows(firmalar)
    print(f" {CIKTI_CSV}")


def ozet(firmalar: list):
    print("\n─── Özet ──────────────────────────────────────────")
    for kat, sayi in Counter(f["kategori"] for f in firmalar).most_common():
        g = sum(1 for f in firmalar if f["kategori"] == kat and f["gorsel_url"])
        n = sum(1 for f in firmalar if f["kategori"] == kat and f["neden"])
        print(f"  {kat:<22} {sayi:>4}   görsel:{g:>4}   neden:{n:>4}")
    print(f"\nToplam:{len(firmalar)}  "
          f"Görsel:{sum(1 for f in firmalar if f['gorsel_url'])}  "
          f"Neden:{sum(1 for f in firmalar if f['neden'])}")
    print("────────────────────────────────────────────────────")


def main(headless: bool = True, debug: bool = False):
    durum            = ilerleme_yukle()
    tum_firmalar     = durum.get("firmalar", [])
    tamamlanan_kat   = set(durum.get("tamamlanan_kategoriler", []))
    detay_tamamlanan = set(durum.get("detay_tamamlanan", []))

    kategoriler = KATEGORILER[:1] if debug else KATEGORILER
    kalan_kat   = [k for k in kategoriler if k["ad"] not in tamamlanan_kat]

    print("Chrome başlatılıyor...")
    driver = driver_olustur(headless)

    try:
        if kalan_kat:
            print(f"\n══ AŞAMA 1: {len(kalan_kat)} kategori taranıyor ══")
            for kat in kalan_kat:
                print(f"  [{kat['ad']}] ...", end=" ", flush=True)
                driver   = guvenli_get(driver, kat["url"], headless)
                firmalar = kategori_cek(driver, kat)
                g = sum(1 for f in firmalar if f["gorsel_url"])
                print(f"{len(firmalar)} firma, {g} görsel")
                tum_firmalar.extend(firmalar)
                tamamlanan_kat.add(kat["ad"])
                durum.update({
                    "firmalar": tum_firmalar,
                    "tamamlanan_kategoriler": list(tamamlanan_kat),
                    "detay_tamamlanan": list(detay_tamamlanan),
                })
                ilerleme_kaydet(durum)
                time.sleep(0.8)

        hedef       = tum_firmalar[:3] if debug else tum_firmalar
        bekleyenler = [f for f in hedef if f["firma_url"] not in detay_tamamlanan]

        print(f"\n══ AŞAMA 2: {len(bekleyenler)} firma detay sayfası çekiliyor ══")
        for i, firma in enumerate(hedef, 1):
            if firma["firma_url"] in detay_tamamlanan:
                continue

            print(f"  [{i:>4}/{len(hedef)}] {firma['firma_adi']:<28}", end=" ", flush=True)
            driver        = guvenli_get(driver, firma["firma_url"], headless)
            firma["neden"] = detay_cek(driver)
            print(f"→ {len(firma['neden'])} karakter")

            detay_tamamlanan.add(firma["firma_url"])

            if i % 10 == 0:
                durum.update({
                    "firmalar": tum_firmalar,
                    "detay_tamamlanan": list(detay_tamamlanan),
                })
                ilerleme_kaydet(durum)

            time.sleep(0.5)

    except KeyboardInterrupt:
        print("\n⚠️ Durduruluyor, kaydediliyor...", flush=True)
    finally:
        try:
            driver.quit()
        except Exception:
            pass
        print("Tarayıcı kapatıldı.")
        durum.update({
            "firmalar": tum_firmalar,
            "tamamlanan_kategoriler": list(tamamlanan_kat),
            "detay_tamamlanan": list(detay_tamamlanan),
        })
        ilerleme_kaydet(durum)

    if tum_firmalar:
        kaydet(tum_firmalar)
        ozet(tum_firmalar)
        if len(detay_tamamlanan) >= len(tum_firmalar):
            try:
                os.remove(ILERLEME_DOSYA)
            except Exception:
                pass
    else:
        print("⚠️ Hiç veri çekilemedi.")


if _name_ == "_main_":
    main(
        headless = "--headless" in sys.argv,
        debug    = "--debug"    in sys.argv,
    )