import json
import csv
import time
import sys
import os
import posixpath
from collections import Counter
from urllib.parse import urlparse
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

ILERLEME_DOSYA = "ilerleme_dedektif.json"
CIKTI_JSON     = "boykot_dedektif.json"
CIKTI_CSV      = "boykot_dedektif.csv"
ELEM_TIMEOUT   = 15
BASE_URL       = "https://boykotdedektifi.com"

KATEGORILER = [
    {"ad": "Kahve",                          "url": f"{BASE_URL}/c/kahve-1"},
    {"ad": "Giyim-Tekstil",                  "url": f"{BASE_URL}/c/giyim-tekstil-2"},
    {"ad": "İçecek",                         "url": f"{BASE_URL}/c/icecek-3"},
    {"ad": "Kozmetik",                       "url": f"{BASE_URL}/c/kozmetik-5"},
    {"ad": "Otomotiv",                       "url": f"{BASE_URL}/c/otomotiv-6"},
    {"ad": "İşletme",                        "url": f"{BASE_URL}/c/isletme-7"},
    {"ad": "Yakıt",                          "url": f"{BASE_URL}/c/yakit-8"},
    {"ad": "Eğlence",                        "url": f"{BASE_URL}/c/eglence-9"},
    {"ad": "Finans",                         "url": f"{BASE_URL}/c/finans-11"},
    {"ad": "Sağlık",                         "url": f"{BASE_URL}/c/saglik-12"},
    {"ad": "Temizlik-Diğer",                 "url": f"{BASE_URL}/c/temizlik-diger-13"},
    {"ad": "Sigorta",                        "url": f"{BASE_URL}/c/sigorta-14"},
    {"ad": "Oyuncak",                        "url": f"{BASE_URL}/c/oyuncak-15"},
    {"ad": "Şirket",                         "url": f"{BASE_URL}/c/sirket-16"},
    {"ad": "Süpermarket",                    "url": f"{BASE_URL}/c/supermarket-18"},
    {"ad": "Teknolojik Cihazlar",            "url": f"{BASE_URL}/c/teknolojik-cihazlar-19"},
    {"ad": "Kişisel Bakım-Diğer",            "url": f"{BASE_URL}/c/kisisel-bakim-diger-20"},
    {"ad": "Seyahat-Konaklama",              "url": f"{BASE_URL}/c/seyahat-konaklama-21"},
    {"ad": "Hurma",                          "url": f"{BASE_URL}/c/hurma-22"},
    {"ad": "Sigara",                         "url": f"{BASE_URL}/c/sigara-23"},
    {"ad": "Kırtasiye",                      "url": f"{BASE_URL}/c/kirtasiye-26"},
    {"ad": "Beyaz Eşya",                     "url": f"{BASE_URL}/c/beyaz-esya-28"},
    {"ad": "E-ticaret",                      "url": f"{BASE_URL}/c/e-ticaret-29"},
    {"ad": "Elektrikli Ev Aletleri",         "url": f"{BASE_URL}/c/elektrikli-ev-aletleri-31"},
    {"ad": "İnşaat-Tesisat",                 "url": f"{BASE_URL}/c/insaat-tesisat-32"},
    {"ad": "Ev Ürünleri",                    "url": f"{BASE_URL}/c/ev-urunleri-35"},
    {"ad": "Oyun",                           "url": f"{BASE_URL}/c/oyun-36"},
    {"ad": "Süt Ürünleri",                   "url": f"{BASE_URL}/c/sut-urunleri-40"},
    {"ad": "Cips",                           "url": f"{BASE_URL}/c/cips-41"},
    {"ad": "Bisküvi",                        "url": f"{BASE_URL}/c/biskuvi-42"},
    {"ad": "Kek",                            "url": f"{BASE_URL}/c/kek-43"},
    {"ad": "Çikolata",                       "url": f"{BASE_URL}/c/cikolata-44"},
    {"ad": "Gofret",                         "url": f"{BASE_URL}/c/gofret-45"},
    {"ad": "Dondurma",                       "url": f"{BASE_URL}/c/dondurma-46"},
    {"ad": "Yemiş-Çekirdek",                 "url": f"{BASE_URL}/c/yemis-cekirdek-47"},
    {"ad": "Kahvaltılık",                    "url": f"{BASE_URL}/c/kahvaltilik-49"},
    {"ad": "Temel Gıda",                     "url": f"{BASE_URL}/c/temel-gida-50"},
    {"ad": "Et ve Ürünleri",                 "url": f"{BASE_URL}/c/et-ve-urunleri-51"},
    {"ad": "Su",                             "url": f"{BASE_URL}/c/su-52"},
    {"ad": "Gazlı İçecekler",               "url": f"{BASE_URL}/c/gazli-icecekler-53"},
    {"ad": "Çay",                            "url": f"{BASE_URL}/c/cay-55"},
    {"ad": "Bebek Ürünleri",                 "url": f"{BASE_URL}/c/bebek-urunleri-56"},
    {"ad": "Ayakkabı",                       "url": f"{BASE_URL}/c/ayakkabi-57"},
    {"ad": "Cilt Bakımı",                    "url": f"{BASE_URL}/c/cilt-bakimi-59"},
    {"ad": "Diş Bakımı",                     "url": f"{BASE_URL}/c/dis-bakimi-60"},
    {"ad": "Saç Bakımı",                     "url": f"{BASE_URL}/c/sac-bakimi-61"},
    {"ad": "Deterjan",                       "url": f"{BASE_URL}/c/deterjan-63"},
    {"ad": "Çamaşır Yumuşatıcıları",        "url": f"{BASE_URL}/c/camasir-yumusaticilari-64"},
    {"ad": "Yüzey Temizliği",               "url": f"{BASE_URL}/c/yuzey-temizligi-65"},
    {"ad": "Sabun",                          "url": f"{BASE_URL}/c/sabun-66"},
    {"ad": "Kolonya",                        "url": f"{BASE_URL}/c/kolonya-67"},
    {"ad": "Koku Spreyleri",                 "url": f"{BASE_URL}/c/koku-spreyleri-68"},
    {"ad": "Peçete",                         "url": f"{BASE_URL}/c/pecete-69"},
    {"ad": "Termos",                         "url": f"{BASE_URL}/c/termos-70"},
    {"ad": "Mutfak Eşyaları",               "url": f"{BASE_URL}/c/mutfak-esyalari-71"},
    {"ad": "Mobilya",                        "url": f"{BASE_URL}/c/mobilya-74"},
    {"ad": "Arama Motoru",                   "url": f"{BASE_URL}/c/arama-motoru-81"},
    {"ad": "Bilgisayar Bileşenleri",         "url": f"{BASE_URL}/c/bilgisayar-bilesenleri-82"},
    {"ad": "Yazılım",                        "url": f"{BASE_URL}/c/yazilim-83"},
    {"ad": "Medya",                          "url": f"{BASE_URL}/c/medya-85"},
    {"ad": "Pil-Batarya",                    "url": f"{BASE_URL}/c/pil-batarya-87"},
    {"ad": "Araç Lastiği",                   "url": f"{BASE_URL}/c/arac-lastigi-88"},
    {"ad": "Otomotiv Ürünleri",              "url": f"{BASE_URL}/c/otomotiv-urunleri-89"},
    {"ad": "Teknolojik Cihaz Aksesuarları", "url": f"{BASE_URL}/c/teknolojik-cihaz-aksesuarlari-92"},
    {"ad": "Haşere İlacı",                  "url": f"{BASE_URL}/c/hasere-ilaci-95"},
    {"ad": "Sakız-Şekerleme",               "url": f"{BASE_URL}/c/sakiz-sekerleme-98"},
    {"ad": "Evcil Hayvan",                   "url": f"{BASE_URL}/c/evcil-hayvan-99"},
    {"ad": "Tarım-Ziraat",                   "url": f"{BASE_URL}/c/tarim-ziraat-100"},
]

ALANLAR = [
    "kategori", "firma_adi", "firma_url", "gorsel_url",
    "neden",
    "alternatif_adi", "alternatif_gorsel_url",
]

ETIKET_PREFIXLER = [
    "BOYKOT Listesinde", "Şüpheli", "Güvenli",
    "Boykotlu Değil", "Kısmen Boykot", "Ahlaken Boykot",
]

GORSEL_ENGEL = ["192x192", "pwa", "placeholder", "default", "no-image"]



def url_temizle(v: str) -> str:
    if not v:
        return ""
    if v.startswith("/"):
        v = BASE_URL + v
    parsed = urlparse(v)
    clean  = parsed._replace(path=posixpath.normpath(parsed.path))
    return clean.geturl()


def gorsel_gecerli_mi(url: str) -> bool:
    if not url:
        return False
    return not any(engel in url for engel in GORSEL_ENGEL)


def gorsel_al(img) -> str:
    for attr in ["data-src", "data-lazy-src", "data-original", "data-lazy", "src"]:
        try:
            v = (img.get_attribute(attr) or "").strip()
            if v and not v.startswith("data:") and v not in ("#", "/", ""):
                return url_temizle(v)
        except Exception:
            continue
    return ""


def adi_temizle(raw: str, href: str) -> str:
    satirlar = [s.strip() for s in raw.strip().split("\n") if s.strip()]
    for s in satirlar:
        if s not in ETIKET_PREFIXLER:
            return s
    slug = href.rstrip("/").split("/b/")[-1]
    return slug.rsplit("-", 1)[0].replace("-", " ").title()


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
            pos += 600
            driver.execute_script(f"window.scrollTo(0, {pos});")
            time.sleep(0.07)
        driver.execute_script("window.scrollTo(0, 0);")
        time.sleep(0.2)
    except Exception:
        pass




def kategori_cek(driver, kategori: dict) -> list:
    bekle_ve_durdur(driver, "a[href*='/b/']", timeout=ELEM_TIMEOUT)
    sayfayi_kaydir(driver)
    time.sleep(0.5)

    firmalar  = []
    seen_urls = set()

    try:
        linkler = driver.find_elements(By.CSS_SELECTOR, "a[href*='/b/']")
    except Exception:
        return firmalar

    for a in linkler:
        try:
            href = (a.get_attribute("href") or "").strip()
            if not href or "/b/" not in href or href in seen_urls:
                continue
            seen_urls.add(href)

            try:
                adi = adi_temizle(a.text, href)
                if adi in ETIKET_PREFIXLER or not adi:
                    parent_text = driver.execute_script(
                        "return arguments[0].parentElement.innerText || ''", a
                    )
                    adi = adi_temizle(parent_text, href)
            except Exception:
                slug = href.rstrip("/").split("/b/")[-1]
                adi  = slug.rsplit("-", 1)[0].replace("-", " ").title()

            firmalar.append({
                "kategori":              kategori["ad"],
                "firma_adi":             adi,
                "firma_url":             href,
                "gorsel_url":            "",
                "neden":                 "",
                "alternatif_adi":        "",
                "alternatif_gorsel_url": "",
            })

        except Exception:
            continue

    return firmalar



def detay_cek(driver) -> dict:
    bekle_ve_durdur(driver, "strong.fw-normal, .alternative-card, img", timeout=ELEM_TIMEOUT)
    time.sleep(0.3)

    neden             = ""
    alternatif_adlari = []
    alternatif_gorsel = []
    firma_gorsel      = ""


    for sel in [
        "img[src*='/logo/brand']",
        "img[src*='/assets/images/logo']",
        ".brand-c-image img",
        ".brand-detail-image img",
        ".brand-image img",
        ".brand-logo img",
    ]:
        try:
            img = driver.find_element(By.CSS_SELECTOR, sel)
            g   = gorsel_al(img)
            if gorsel_gecerli_mi(g):
                firma_gorsel = g
                break
        except Exception:
            pass

    if not firma_gorsel:
        try:
            for img in driver.find_elements(By.TAG_NAME, "img"):
                g = gorsel_al(img)
                if gorsel_gecerli_mi(g):
                    firma_gorsel = g
                    break
        except Exception:
            pass

    try:
        for el in driver.find_elements(By.CSS_SELECTOR, "strong.fw-normal"):
            t = el.text.strip()
            if len(t) >= 20:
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
                and "boykotdedektifi.com" not in p.text.lower()
                and "paylaş" not in p.text.lower()
            ]
            if adaylar:
                neden = max(adaylar, key=len)
        except Exception:
            pass

    try:
        kartlar = driver.find_elements(By.CSS_SELECTOR, ".alternative-card")
        for kart in kartlar:
            gorsel  = ""
            alt_adi = ""
            try:
                img     = kart.find_element(By.TAG_NAME, "img")
                gorsel  = gorsel_al(img)
                alt_adi = (img.get_attribute("alt") or "").strip()
            except Exception:
                pass

            if not alt_adi:
                try:
                    alt_adi = kart.text.strip().split("\n")[0]
                except Exception:
                    pass

            if alt_adi or gorsel:
                alternatif_adlari.append(alt_adi)
                alternatif_gorsel.append(gorsel)
    except Exception:
        pass

    return {
        "gorsel_url":            firma_gorsel,
        "neden":                 neden,
        "alternatif_adi":        " | ".join(filter(None, alternatif_adlari)),
        "alternatif_gorsel_url": " | ".join(filter(None, alternatif_gorsel)),
    }



def ilerleme_yukle() -> dict:
    if os.path.exists(ILERLEME_DOSYA):
        try:
            with open(ILERLEME_DOSYA, "r", encoding="utf-8") as f:
                d = json.load(f)
                print(
                    f"⚡ Kaldığı yerden devam: "
                    f"{len(d.get('tamamlanan_kategoriler', []))} kategori, "
                    f"{len(d.get('firmalar', []))} firma yüklü."
                )
                return d
        except Exception:
            pass
    return {"tamamlanan_kategoriler": [], "firmalar": [], "detay_tamamlanan": []}


def ilerleme_kaydet(durum: dict):
    with open(ILERLEME_DOSYA, "w", encoding="utf-8") as f:
        json.dump(durum, f, ensure_ascii=False)


def kaydet(firmalar: list):
    seen = set()
    uniq = []
    for f in firmalar:
        key = f["firma_url"]
        if key not in seen:
            seen.add(key)
            uniq.append(f)

    print(f"\n  Toplam: {len(firmalar)}  →  Uniq firma: {len(uniq)}")

    gruplu = {}
    for f in uniq:
        gruplu.setdefault(f["kategori"], []).append(f)

    with open(CIKTI_JSON, "w", encoding="utf-8") as fp:
        json.dump(gruplu, fp, ensure_ascii=False, indent=2)
    print(f"  ✔️ {CIKTI_JSON}")

    with open(CIKTI_CSV, "w", newline="", encoding="utf-8-sig") as fp:
        w = csv.DictWriter(fp, fieldnames=ALANLAR)
        w.writeheader()
        w.writerows(uniq)
    print(f"  ✔️ {CIKTI_CSV}")


def ozet(firmalar: list):
    print("\n─── Özet ──────────────────────────────────────────")
    for kat, sayi in Counter(f["kategori"] for f in firmalar).most_common():
        g = sum(1 for f in firmalar if f["kategori"] == kat and f["gorsel_url"])
        n = sum(1 for f in firmalar if f["kategori"] == kat and f["neden"])
        a = sum(1 for f in firmalar if f["kategori"] == kat and f["alternatif_adi"])
        print(f"  {kat:<30} {sayi:>4}   görsel:{g:>4}   neden:{n:>4}   alt:{a:>4}")
    print(f"\nToplam    : {len(firmalar)}")
    print(f"Görsel    : {sum(1 for f in firmalar if f['gorsel_url'])}")
    print(f"Neden     : {sum(1 for f in firmalar if f['neden'])}")
    print(f"Alternatif: {sum(1 for f in firmalar if f['alternatif_adi'])}")
    print("────────────────────────────────────────────────────")



def main(headless: bool = True, debug: bool = False):
    durum            = ilerleme_yukle()
    tum_firmalar     = durum.get("firmalar", [])
    tamamlanan_kat   = set(durum.get("tamamlanan_kategoriler", []))
    detay_tamamlanan = set(durum.get("detay_tamamlanan", []))

    kategoriler = KATEGORILER[:2] if debug else KATEGORILER
    kalan_kat   = [k for k in kategoriler if k["ad"] not in tamamlanan_kat]

    print("Chrome başlatılıyor...")
    driver = driver_olustur(headless)

    try:
        # ── AŞAMA 1: Kategori listeleri ──
        if kalan_kat:
            print(f"\n══ AŞAMA 1: {len(kalan_kat)} kategori taranıyor ══")
            for kat in kalan_kat:
                print(f"  [{kat['ad']}] ...", end=" ", flush=True)
                driver   = guvenli_get(driver, kat["url"], headless)
                firmalar = kategori_cek(driver, kat)
                print(f"{len(firmalar)} firma")

                for f in firmalar:
                    print(f"    • {f['firma_adi']}", flush=True)

                tum_firmalar.extend(firmalar)
                tamamlanan_kat.add(kat["ad"])
                durum.update({
                    "firmalar": tum_firmalar,
                    "tamamlanan_kategoriler": list(tamamlanan_kat),
                    "detay_tamamlanan": list(detay_tamamlanan),
                })
                ilerleme_kaydet(durum)
                time.sleep(0.8)

        hedef       = tum_firmalar[:5] if debug else tum_firmalar
        bekleyenler = [f for f in hedef if f["firma_url"] not in detay_tamamlanan]

        print(f"\n══ AŞAMA 2: {len(bekleyenler)} firma detay sayfası çekiliyor ══")
        for i, firma in enumerate(hedef, 1):
            if firma["firma_url"] in detay_tamamlanan:
                continue

            print(f"  [{i:>4}/{len(hedef)}] {firma['firma_adi']:<30}", end=" ", flush=True)
            driver = guvenli_get(driver, firma["firma_url"], headless)
            bilgi  = detay_cek(driver)

            firma["gorsel_url"]            = bilgi["gorsel_url"] or firma["gorsel_url"]
            firma["neden"]                 = bilgi["neden"]
            firma["alternatif_adi"]        = bilgi["alternatif_adi"]
            firma["alternatif_gorsel_url"] = bilgi["alternatif_gorsel_url"]

            neden_len  = len(firma["neden"])
            alt_sayi   = len([x for x in firma["alternatif_adi"].split(" | ") if x])
            gorsel_str = firma["gorsel_url"] if firma["gorsel_url"] else "(görsel yok)"
            print(f"→ neden:{neden_len}k  alt:{alt_sayi}  gorsel:{gorsel_str}", flush=True)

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
                print("  ilerleme_dedektif.json temizlendi.")
            except Exception:
                pass
    else:
        print("⚠️ Hiç veri çekilemedi.")


if _name_ == "_main_":
    main(
        headless = "--headless" in sys.argv,
        debug    = "--debug"    in sys.argv,
    )