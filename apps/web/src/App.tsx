// SPDX-License-Identifier: GPL-3.0-or-later

import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  BadgeCheck,
  Briefcase,
  Calendar,
  Car,
  Copy,
  FileText,
  Folder,
  FolderOpen,
  Grid,
  HeartPulse,
  Home,
  Languages,
  LayoutDashboard,
  Lock,
  Moon,
  Pin,
  Plus,
  Search,
  Settings,
  Shield,
  Sun,
  Trash2,
  Upload,
  Wallet,
  X,
} from 'lucide-react';
import {
  CalendarDateValue,
  CalendarOrigin,
  ENGLISH_JALALI_MONTH_NAMES,
  PERSIAN_MONTH_NAMES,
  daysInJalaliMonth,
  daysUntilIsoDate,
  formatCalendarDate,
  gregorianIsoToJalali,
  jalaliToGregorianIso,
  toPersianDigits,
} from './core/calendar/jalaliCalendar';
import {
  VaultEnvelopeHeader,
  VaultKeys,
  generateUuidV4,
  zeroizeVaultKeys,
} from './core/crypto/vaultCrypto';
import { matchesQuery } from './core/normalization/persianNormalizer';
import {
  CategoryRecord,
  DocumentRecord,
  LanguageCode,
  ThemePreference,
  VaultSnapshot,
  buildDocumentSearchTokens,
} from './core/models/vaultModels';
import {
  BrowserStorageCapabilities,
  StartupUiPreferences,
  createWebVault,
  deleteWebBlob,
  detectStorageCapabilities,
  loadStartupPreferences,
  loadVaultHeader,
  readAndVerifyWebAttachment,
  saveStartupPreferences,
  saveWebSnapshot,
  unlockWebVault,
  withVaultLock,
  writeWebEncryptedAttachment,
} from './core/storage/webVaultStorage';
import { getMessages } from './i18n/messages';

type Gate = 'loading' | 'onboarding' | 'locked' | 'unlocked';
type Tab = 'dashboard' | 'library' | 'categories' | 'settings';
type LibraryFilter = 'all' | 'pinned' | 'expiring' | 'archived';

function CategoryIcon({ iconKey }: { iconKey: string }) {
  switch (iconKey) {
    case 'badge':
      return <BadgeCheck size={20} />;
    case 'medical':
      return <HeartPulse size={20} />;
    case 'finance':
      return <Wallet size={20} />;
    case 'home':
      return <Home size={20} />;
    case 'car':
      return <Car size={20} />;
    case 'work':
      return <Briefcase size={20} />;
    default:
      return <Folder size={20} />;
  }
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

function useAnimatedModalClose(onClose: () => void) {
  const [isClosing, setIsClosing] = useState(false);
  const isClosingRef = useRef(false);
  const closeActionRef = useRef<() => void>(onClose);
  const onCloseRef = useRef(onClose);
  onCloseRef.current = onClose;

  const requestClose = useCallback((afterClose?: () => void) => {
    if (isClosingRef.current) return;
    isClosingRef.current = true;
    closeActionRef.current = afterClose ?? onCloseRef.current;
    setIsClosing(true);
  }, []);

  useEffect(() => {
    if (!isClosing) return;
    const delay = window.matchMedia('(prefers-reduced-motion: reduce)').matches
      ? 0
      : 160;
    const timer = window.setTimeout(() => closeActionRef.current(), delay);
    return () => window.clearTimeout(timer);
  }, [isClosing]);

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        event.preventDefault();
        requestClose();
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [requestClose]);

  return { isClosing, requestClose };
}

export function App() {
  const [gate, setGate] = useState<Gate>('loading');
  const [prefs, setPrefs] = useState<StartupUiPreferences>({
    preferred_language: 'fa-IR',
    default_calendar: 'jalali',
    theme_preference: 'system',
    active_vault_id: null,
  });
  const [header, setHeader] = useState<VaultEnvelopeHeader | null>(null);
  const [snapshot, setSnapshot] = useState<VaultSnapshot | null>(null);
  const [keys, setKeys] = useState<VaultKeys | null>(null);
  const [capabilities, setCapabilities] = useState<BrowserStorageCapabilities | null>(null);

  const [tab, setTab] = useState<Tab>('dashboard');
  const [libraryFilter, setLibraryFilter] = useState<LibraryFilter>('all');
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [showImport, setShowImport] = useState(false);
  const [detailDocId, setDetailDocId] = useState<string | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const searchInputRef = useRef<HTMLInputElement>(null);

  const lang = snapshot?.vault.preferred_language ?? prefs.preferred_language;
  const isPersian = lang === 'fa-IR';
  const defaultCalendar = snapshot?.vault.default_calendar ?? prefs.default_calendar;
  const themePref = snapshot?.vault.theme_preference ?? prefs.theme_preference;
  const t = useMemo(() => getMessages(lang), [lang]);

  useEffect(() => {
    document.documentElement.lang = isPersian ? 'fa' : 'en';
    document.documentElement.dir = isPersian ? 'rtl' : 'ltr';
  }, [isPersian]);

  useEffect(() => {
    const prefersDark =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-color-scheme: dark)').matches;
    const effective =
      themePref === 'system' ? (prefersDark ? 'dark' : 'light') : themePref;
    document.documentElement.setAttribute('data-theme', effective);
  }, [themePref]);

  useEffect(() => {
    (async () => {
      const [loadedPrefs, caps] = await Promise.all([
        loadStartupPreferences(),
        detectStorageCapabilities(),
      ]);
      setPrefs(loadedPrefs);
      setCapabilities(caps);
      if (loadedPrefs.active_vault_id) {
        const hdr = await loadVaultHeader(loadedPrefs.active_vault_id);
        if (hdr) {
          setHeader(hdr);
          setGate('locked');
          return;
        }
      }
      setGate('onboarding');
    })();
  }, []);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (gate !== 'unlocked') return;
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setTab('library');
        setTimeout(() => searchInputRef.current?.focus(), 40);
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [gate]);

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 2400);
  };

  const updatePreferences = async (patch: Partial<StartupUiPreferences>) => {
    const nextPrefs: StartupUiPreferences = { ...prefs, ...patch };
    setPrefs(nextPrefs);
    await saveStartupPreferences(nextPrefs);
    if (snapshot && keys) {
      const nextSnap: VaultSnapshot = {
        ...snapshot,
        vault: {
          ...snapshot.vault,
          preferred_language: nextPrefs.preferred_language,
          default_calendar: nextPrefs.default_calendar,
          theme_preference: nextPrefs.theme_preference,
          updated_at: new Date().toISOString(),
        },
      };
      setSnapshot(nextSnap);
      await withVaultLock(() => saveWebSnapshot(keys, nextSnap));
    }
  };

  const toggleLang = () => {
    const nextLang: LanguageCode = isPersian ? 'en-US' : 'fa-IR';
    updatePreferences({
      preferred_language: nextLang,
      default_calendar: nextLang === 'fa-IR' ? 'jalali' : 'gregorian',
    });
  };

  const cycleTheme = () => {
    const next: ThemePreference =
      themePref === 'system' ? 'light' : themePref === 'light' ? 'dark' : 'system';
    updatePreferences({ theme_preference: next });
  };

  const lockVault = () => {
    zeroizeVaultKeys(keys);
    setKeys(null);
    setSnapshot(null);
    setDetailDocId(null);
    setShowImport(false);
    setGate('locked');
  };

  const handleAddSampleRecords = async () => {
    if (!snapshot || !keys) return;
    const now = new Date();
    const plusDays = (d: number) => {
      const dt = new Date(now.getTime() + d * 86400000);
      return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}-${String(dt.getDate()).padStart(2, '0')}`;
    };
    const sampleAttachment = await writeWebEncryptedAttachment(
      keys,
      'national-id-sample.txt',
      'text/plain',
      new TextEncoder().encode('LifeVault Web encrypted attachment fixture'),
    );

    const samples: DocumentRecord[] = [
      {
        doc_id: generateUuidV4(),
        title: 'کارت ملی هوشمند',
        category_id: '10000000-0000-4000-8000-000000000001',
        owner_label: isPersian ? 'خودم' : 'Self',
        tags: ['هویتی', 'national-id'],
        reference_number: '0019283746',
        issue_date: null,
        expiry_date: { iso_date: plusDays(24), calendar_origin: 'jalali' },
        reminder_days: [90, 30, 7],
        notes: 'کارت‌ملی هوشمند صادره از تهران',
        extracted_text: null,
        is_pinned: true,
        is_archived: false,
        attachments: [sampleAttachment],
        revision: 1,
        created_at: now.toISOString(),
        updated_at: now.toISOString(),
      },
      {
        doc_id: generateUuidV4(),
        title: 'Passport — گذرنامه',
        category_id: '10000000-0000-4000-8000-000000000001',
        owner_label: isPersian ? 'خودم' : 'Self',
        tags: ['travel', 'سفر'],
        reference_number: 'P94827105',
        issue_date: null,
        expiry_date: { iso_date: plusDays(420), calendar_origin: 'gregorian' },
        reminder_days: [90, 30, 7],
        notes: 'Valid international passport for airport check-in',
        extracted_text: null,
        is_pinned: true,
        is_archived: false,
        attachments: [],
        revision: 1,
        created_at: now.toISOString(),
        updated_at: now.toISOString(),
      },
      {
        doc_id: generateUuidV4(),
        title: 'بیمه‌نامه شخص ثالث خودرو',
        category_id: '10000000-0000-4000-8000-000000000005',
        owner_label: isPersian ? 'خانواده' : 'Family',
        tags: ['بیمه', 'خودرو'],
        reference_number: 'INS-1405-7742',
        issue_date: null,
        expiry_date: { iso_date: plusDays(12), calendar_origin: 'jalali' },
        reminder_days: [90, 30, 7],
        notes: 'تمدید سالانه بیمه شخص ثالث',
        extracted_text: null,
        is_pinned: false,
        is_archived: false,
        attachments: [],
        revision: 1,
        created_at: now.toISOString(),
        updated_at: now.toISOString(),
      },
    ];

    const nextSnap: VaultSnapshot = {
      ...snapshot,
      vault: { ...snapshot.vault, updated_at: now.toISOString() },
      documents: [...samples, ...snapshot.documents],
    };
    setSnapshot(nextSnap);
    await withVaultLock(() => saveWebSnapshot(keys, nextSnap));
  };

  if (gate === 'loading') {
    return (
      <div className="lv-shell" style={{ alignItems: 'center', justifyContent: 'center' }}>
        <Shield size={34} color="var(--primary)" />
      </div>
    );
  }

  if (gate === 'onboarding') {
    return (
      <OnboardingView
        t={t}
        isPersian={isPersian}
        defaultCalendar={defaultCalendar}
        themePref={themePref}
        onToggleLang={toggleLang}
        onCycleTheme={cycleTheme}
        onChangeCalendar={(cal) => updatePreferences({ default_calendar: cal })}
        onCreate={async (pass) => {
          const res = await createWebVault({
            passphrase: pass,
            preferredLanguage: prefs.preferred_language,
            defaultCalendar: prefs.default_calendar,
            themePreference: prefs.theme_preference,
          });
          setHeader(res.header);
          setKeys(res.keys);
          setSnapshot(res.snapshot);
          setPrefs((p) => ({ ...p, active_vault_id: res.header.vault_id }));
          setCapabilities(await detectStorageCapabilities());
          setGate('unlocked');
        }}
      />
    );
  }

  if (gate === 'locked' && header) {
    return (
      <UnlockView
        t={t}
        isPersian={isPersian}
        themePref={themePref}
        onToggleLang={toggleLang}
        onCycleTheme={cycleTheme}
        onUnlock={async (pass) => {
          const res = await unlockWebVault(header.vault_id, pass);
          setKeys(res.keys);
          setSnapshot(res.snapshot);
          setGate('unlocked');
        }}
      />
    );
  }

  if (!snapshot || !keys) return null;

  const activeDocs = snapshot.documents.filter((d) => !d.is_archived);
  const pinnedDocs = activeDocs.filter((d) => d.is_pinned);
  const expiringDocs = activeDocs
    .filter((d) => d.expiry_date && daysUntilIsoDate(d.expiry_date.iso_date) <= 60)
    .sort(
      (a, b) =>
        daysUntilIsoDate(a.expiry_date!.iso_date) - daysUntilIsoDate(b.expiry_date!.iso_date),
    );

  const categoryFor = (id: string): CategoryRecord =>
    snapshot.categories.find((c) => c.category_id === id) ??
    snapshot.categories[snapshot.categories.length - 1];

  const filteredLibrary = snapshot.documents.filter((doc) => {
    if ((libraryFilter === 'archived') !== doc.is_archived) return false;
    if (selectedCategory && doc.category_id !== selectedCategory) return false;
    if (libraryFilter === 'pinned' && !doc.is_pinned) return false;
    if (libraryFilter === 'expiring') {
      if (!doc.expiry_date || daysUntilIsoDate(doc.expiry_date.iso_date) > 60) return false;
    }
    if (searchQuery.trim()) {
      const tokens = buildDocumentSearchTokens(doc);
      if (!matchesQuery(tokens, searchQuery)) return false;
    }
    return true;
  });

  const detailDoc = detailDocId
    ? snapshot.documents.find((d) => d.doc_id === detailDocId) ?? null
    : null;

  return (
    <div className="lv-app-layout">
      <aside className="lv-sidebar">
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '6px 8px 16px' }}>
          <div
            style={{
              width: 38,
              height: 38,
              borderRadius: 12,
              background: 'var(--accent-soft)',
              display: 'grid',
              placeItems: 'center',
              color: 'var(--primary)',
            }}
          >
            <Shield size={20} />
          </div>
          <strong>{t.appTitle}</strong>
        </div>

        <button className={`lv-nav-btn ${tab === 'dashboard' ? 'active' : ''}`} aria-current={tab === 'dashboard' ? 'page' : undefined} onClick={() => setTab('dashboard')}>
          <LayoutDashboard size={18} /> {t.navDashboard}
        </button>
        <button className={`lv-nav-btn ${tab === 'library' ? 'active' : ''}`} aria-current={tab === 'library' ? 'page' : undefined} onClick={() => setTab('library')}>
          <FolderOpen size={18} /> {t.navLibrary}
        </button>
        <button className={`lv-nav-btn ${tab === 'categories' ? 'active' : ''}`} aria-current={tab === 'categories' ? 'page' : undefined} onClick={() => setTab('categories')}>
          <Grid size={18} /> {t.navCategories}
        </button>
        <button className={`lv-nav-btn ${tab === 'settings' ? 'active' : ''}`} aria-current={tab === 'settings' ? 'page' : undefined} onClick={() => setTab('settings')}>
          <Settings size={18} /> {t.navSettings}
        </button>

        <div style={{ marginTop: 'auto', display: 'flex', flexDirection: 'column', gap: 8 }}>
          <button className="lv-btn-primary" onClick={() => setShowImport(true)}>
            <Plus size={18} /> {t.importAction}
          </button>
          <button className="lv-btn-outline" onClick={lockVault}>
            <Lock size={16} /> {t.lockNow}
          </button>
        </div>
      </aside>

      <main className="lv-container">
        <header style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
          <h2 style={{ margin: 0 }}>
            {tab === 'dashboard'
              ? t.dashboardGreeting
              : tab === 'library'
                ? t.navLibrary
                : tab === 'categories'
                  ? t.categoriesTitle
                  : t.navSettings}
          </h2>
          <div style={{ display: 'flex', gap: 8 }}>
            <button className="lv-pill" onClick={toggleLang}>
              <Languages size={15} color="var(--primary)" /> {isPersian ? 'EN' : 'فا'}
            </button>
            <button className="lv-pill" onClick={cycleTheme} aria-label={t.themeLabel}>
              {themePref === 'dark' ? <Moon size={15} /> : <Sun size={15} />}
            </button>
          </div>
        </header>

        {tab === 'dashboard' && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 18 }}>
            <section className="lv-hero">
              <span className="lv-pill" style={{ background: 'var(--surface)', color: 'var(--primary)', marginBottom: 12 }}>
                <Shield size={14} /> {t.offlineBadge}
              </span>
              <h1 style={{ margin: '0 0 6px', fontSize: '1.5rem' }}>{t.dashboardGreeting}</h1>
              <p style={{ margin: '0 0 16px', color: 'var(--text-muted)' }}>
                {t.protectedCount(activeDocs.length)}
              </p>
              <button className="lv-btn-primary" onClick={() => setShowImport(true)}>
                <Plus size={18} /> {t.importAction}
              </button>
            </section>

            {activeDocs.length === 0 ? (
              <div className="lv-card" style={{ textAlign: 'center', padding: 28 }}>
                <h3 style={{ margin: '0 0 8px' }}>{t.emptyTitle}</h3>
                <p style={{ color: 'var(--text-muted)', margin: '0 0 16px' }}>{t.emptySubtitle}</p>
                <button className="lv-btn-outline" onClick={handleAddSampleRecords}>
                  {t.loadSampleRecords}
                </button>
              </div>
            ) : (
              <>
                <section>
                  <h3 style={{ margin: '0 0 10px' }}>{t.expiringSoon}</h3>
                  {expiringDocs.length === 0 ? (
                    <div className="lv-card">{t.noExpiring}</div>
                  ) : (
                    <div className="lv-grid-2">
                      {expiringDocs.slice(0, 4).map((doc) => (
                        <DocumentCardItem
                          key={doc.doc_id}
                          doc={doc}
                          category={categoryFor(doc.category_id)}
                          calendar={defaultCalendar}
                          isPersian={isPersian}
                          t={t}
                          onOpen={() => setDetailDocId(doc.doc_id)}
                          onCopy={(c) => {
                            navigator.clipboard?.writeText(c);
                            showToast(t.referenceCopied);
                          }}
                        />
                      ))}
                    </div>
                  )}
                </section>

                {pinnedDocs.length > 0 && (
                  <section>
                    <h3 style={{ margin: '0 0 10px' }}>{t.pinnedDocs}</h3>
                    <div className="lv-grid-2">
                      {pinnedDocs.map((doc) => (
                        <DocumentCardItem
                          key={doc.doc_id}
                          doc={doc}
                          category={categoryFor(doc.category_id)}
                          calendar={defaultCalendar}
                          isPersian={isPersian}
                          t={t}
                          onOpen={() => setDetailDocId(doc.doc_id)}
                          onCopy={(c) => {
                            navigator.clipboard?.writeText(c);
                            showToast(t.referenceCopied);
                          }}
                        />
                      ))}
                    </div>
                  </section>
                )}
              </>
            )}
          </div>
        )}

        {tab === 'library' && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            <div style={{ position: 'relative' }}>
              <input
                ref={searchInputRef}
                className="lv-input"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder={t.searchHint}
                style={{ paddingInlineStart: 40 }}
              />
              <Search
                size={18}
                style={{
                  position: 'absolute',
                  insetInlineStart: 13,
                  top: '50%',
                  transform: 'translateY(-50%)',
                  color: 'var(--text-muted)',
                }}
              />
            </div>

            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {selectedCategory && (
                <button className="lv-pill" onClick={() => setSelectedCategory(null)}>
                  {isPersian ? categoryFor(selectedCategory).name_fa : categoryFor(selectedCategory).name_en}
                  <X size={14} />
                </button>
              )}
              {(['all', 'pinned', 'expiring', 'archived'] as LibraryFilter[]).map((f) => (
                <button
                  key={f}
                  className="lv-pill"
                  style={
                    libraryFilter === f
                      ? { background: 'var(--accent-soft)', color: 'var(--primary)', borderColor: 'var(--primary)' }
                      : undefined
                  }
                  onClick={() => setLibraryFilter(f)}
                >
                  {f === 'all'
                    ? t.filterAll
                    : f === 'pinned'
                      ? t.filterPinned
                      : f === 'expiring'
                        ? t.filterExpiring
                        : t.filterArchived}
                </button>
              ))}
            </div>

            {filteredLibrary.length === 0 ? (
              <div className="lv-card" style={{ textAlign: 'center', color: 'var(--text-muted)' }}>
                {t.emptyResults}
              </div>
            ) : (
              <div className="lv-grid-2">
                {filteredLibrary.map((doc) => (
                  <DocumentCardItem
                    key={doc.doc_id}
                    doc={doc}
                    category={categoryFor(doc.category_id)}
                    calendar={defaultCalendar}
                    isPersian={isPersian}
                    t={t}
                    onOpen={() => setDetailDocId(doc.doc_id)}
                    onCopy={(c) => {
                      navigator.clipboard?.writeText(c);
                      showToast(t.referenceCopied);
                    }}
                  />
                ))}
              </div>
            )}
          </div>
        )}

        {tab === 'categories' && (
          <div className="lv-grid-2">
            {snapshot.categories.map((cat) => {
              const count = activeDocs.filter((d) => d.category_id === cat.category_id).length;
              return (
                <button
                  key={cat.category_id}
                  className="lv-card lv-card-interactive"
                  style={{ textAlign: 'start', cursor: 'pointer', display: 'flex', flexDirection: 'column', gap: 14 }}
                  onClick={() => {
                    setSelectedCategory(cat.category_id);
                    setTab('library');
                  }}
                >
                  <div
                    style={{
                      width: 42,
                      height: 42,
                      borderRadius: 14,
                      background: 'var(--accent-soft)',
                      color: 'var(--primary)',
                      display: 'grid',
                      placeItems: 'center',
                    }}
                  >
                    <CategoryIcon iconKey={cat.icon_key} />
                  </div>
                  <div>
                    <div style={{ fontWeight: 700 }}>{isPersian ? cat.name_fa : cat.name_en}</div>
                    <div style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>
                      {t.categoryCount(count)}
                    </div>
                  </div>
                </button>
              );
            })}
          </div>
        )}

        {tab === 'settings' && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <section className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
              <h3 style={{ margin: 0 }}>{t.settingsPreferences}</h3>
              <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                <button
                  className="lv-pill"
                  style={lang === 'fa-IR' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                  onClick={() => updatePreferences({ preferred_language: 'fa-IR', default_calendar: 'jalali' })}
                >
                  {t.languagePersian}
                </button>
                <button
                  className="lv-pill"
                  style={lang === 'en-US' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                  onClick={() => updatePreferences({ preferred_language: 'en-US', default_calendar: 'gregorian' })}
                >
                  {t.languageEnglish}
                </button>
              </div>
              <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                <button
                  className="lv-pill"
                  style={defaultCalendar === 'jalali' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                  onClick={() => updatePreferences({ default_calendar: 'jalali' })}
                >
                  {t.calendarJalali}
                </button>
                <button
                  className="lv-pill"
                  style={defaultCalendar === 'gregorian' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                  onClick={() => updatePreferences({ default_calendar: 'gregorian' })}
                >
                  {t.calendarGregorian}
                </button>
              </div>
              <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                {(['system', 'light', 'dark'] as ThemePreference[]).map((th) => (
                  <button
                    key={th}
                    className="lv-pill"
                    style={themePref === th ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                    onClick={() => updatePreferences({ theme_preference: th })}
                  >
                    {th === 'system' ? t.themeSystem : th === 'light' ? t.themeLight : t.themeDark}
                  </button>
                ))}
              </div>
            </section>

            <section className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              <h3 style={{ margin: 0 }}>{t.settingsBrowserStorage}</h3>
              <div
                style={{
                  padding: 12,
                  borderRadius: 14,
                  background: capabilities?.persisted === true ? 'var(--success-bg)' : 'var(--warning-bg)',
                  color: capabilities?.persisted === true ? 'var(--success-fg)' : 'var(--warning-fg)',
                  fontSize: '0.88rem',
                  fontWeight: 600,
                }}
              >
                {capabilities?.persisted === true ? t.storagePersistedOk : t.storageNotPersistedWarning}
              </div>
              {capabilities && (
                <div style={{ fontSize: '0.84rem', color: 'var(--text-muted)' }}>
                  {t.storageCapabilitiesLabel}:{' '}
                  <span className="lv-ltr-code">
                    OPFS={String(capabilities.hasOpfs)} · IDB={String(capabilities.hasIndexedDb)} · WebCrypto=
                    {String(capabilities.hasWebCrypto)} · Locks={String(capabilities.hasLocks)}
                  </span>
                </div>
              )}
            </section>

            <section className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              <h3 style={{ margin: 0 }}>{t.settingsSecurity}</h3>
              <div style={{ fontSize: '0.88rem', fontWeight: 600 }}>
                {t.cryptoSummary(
                  header?.key_slots.passphrase.kdf.m_kib ?? 19456,
                  header?.key_slots.passphrase.kdf.t_iters ?? 4,
                )}
              </div>
              <button className="lv-btn-outline" onClick={lockVault}>
                <Lock size={16} /> {t.lockNow}
              </button>
            </section>
          </div>
        )}
      </main>

      <nav className="lv-mobile-nav">
        <button className={`lv-nav-btn ${tab === 'dashboard' ? 'active' : ''}`} aria-label={t.navDashboard} aria-current={tab === 'dashboard' ? 'page' : undefined} onClick={() => setTab('dashboard')}>
          <LayoutDashboard size={18} />
        </button>
        <button className={`lv-nav-btn ${tab === 'library' ? 'active' : ''}`} aria-label={t.navLibrary} aria-current={tab === 'library' ? 'page' : undefined} onClick={() => setTab('library')}>
          <FolderOpen size={18} />
        </button>
        <button className={`lv-nav-btn ${tab === 'categories' ? 'active' : ''}`} aria-label={t.navCategories} aria-current={tab === 'categories' ? 'page' : undefined} onClick={() => setTab('categories')}>
          <Grid size={18} />
        </button>
        <button className={`lv-nav-btn ${tab === 'settings' ? 'active' : ''}`} aria-label={t.navSettings} aria-current={tab === 'settings' ? 'page' : undefined} onClick={() => setTab('settings')}>
          <Settings size={18} />
        </button>
      </nav>

      {showImport && (
        <ImportModal
          t={t}
          isPersian={isPersian}
          categories={snapshot.categories}
          defaultCalendar={defaultCalendar}
          initialCategoryId={selectedCategory ?? snapshot.categories[0].category_id}
          onClose={() => setShowImport(false)}
          onSave={async (input) => {
            const now = new Date().toISOString();
            const attachments = [];
            if (input.fileBytes && input.fileName && input.mimeType) {
              attachments.push(
                await writeWebEncryptedAttachment(keys, input.fileName, input.mimeType, input.fileBytes),
              );
            }
            const doc: DocumentRecord = {
              doc_id: generateUuidV4(),
              title: input.title,
              category_id: input.categoryId,
              owner_label: input.owner,
              tags: input.tags,
              reference_number: input.referenceNumber || null,
              issue_date: null,
              expiry_date: input.expiryDate,
              reminder_days: [90, 30, 7],
              notes: input.notes,
              extracted_text: null,
              is_pinned: input.isPinned,
              is_archived: false,
              attachments,
              revision: 1,
              created_at: now,
              updated_at: now,
            };
            const nextSnap: VaultSnapshot = {
              ...snapshot,
              vault: { ...snapshot.vault, updated_at: now },
              documents: [doc, ...snapshot.documents],
            };
            setSnapshot(nextSnap);
            await withVaultLock(() => saveWebSnapshot(keys, nextSnap));
          }}
        />
      )}

      {detailDoc && (
        <DetailModal
          t={t}
          doc={detailDoc}
          category={categoryFor(detailDoc.category_id)}
          isPersian={isPersian}
          onClose={() => setDetailDocId(null)}
          onVerifyAttachment={(att) => readAndVerifyWebAttachment(keys, att)}
          onDelete={async () => {
            for (const att of detailDoc.attachments) {
              await deleteWebBlob(keys.vaultId, att.blob_id);
            }
            const nextSnap: VaultSnapshot = {
              ...snapshot,
              documents: snapshot.documents.filter((d) => d.doc_id !== detailDoc.doc_id),
            };
            setSnapshot(nextSnap);
            await withVaultLock(() => saveWebSnapshot(keys, nextSnap));
            setDetailDocId(null);
          }}
        />
      )}

      {toast && (
        <div
          className="lv-toast"
          style={{
            position: 'fixed',
            bottom: 24,
            insetInlineEnd: 24,
            background: 'var(--text)',
            color: 'var(--bg)',
            padding: '10px 16px',
            borderRadius: 12,
            fontWeight: 600,
            zIndex: 60,
          }}
        >
          {toast}
        </div>
      )}
    </div>
  );
}

function DocumentCardItem({
  doc,
  category,
  calendar,
  isPersian,
  t,
  onOpen,
  onCopy,
}: {
  doc: DocumentRecord;
  category: CategoryRecord;
  calendar: CalendarOrigin;
  isPersian: boolean;
  t: ReturnType<typeof getMessages>;
  onOpen: () => void;
  onCopy: (code: string) => void;
}) {
  const days = doc.expiry_date ? daysUntilIsoDate(doc.expiry_date.iso_date) : null;
  return (
    <div
      className="lv-card lv-card-interactive"
      role="button"
      tabIndex={0}
      aria-label={doc.title}
      style={{ display: 'flex', flexDirection: 'column', gap: 10 }}
      onClick={onOpen}
      onKeyDown={(event) => {
        if (event.target !== event.currentTarget) return;
        if (event.key === 'Enter' || event.key === ' ') {
          event.preventDefault();
          onOpen();
        }
      }}
    >
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 10 }}>
        <div style={{ display: 'flex', gap: 10, alignItems: 'center', minWidth: 0 }}>
          <div
            style={{
              width: 40,
              height: 40,
              borderRadius: 12,
              background: 'var(--accent-soft)',
              color: 'var(--primary)',
              display: 'grid',
              placeItems: 'center',
              flexShrink: 0,
            }}
          >
            <CategoryIcon iconKey={category.icon_key} />
          </div>
          <div style={{ minWidth: 0 }}>
            <div className="lv-bidi-plain" style={{ fontWeight: 700, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {doc.title}
            </div>
            <div style={{ fontSize: '0.82rem', color: 'var(--text-muted)' }}>
              {isPersian ? category.name_fa : category.name_en} • {doc.owner_label}
            </div>
          </div>
        </div>
        {doc.is_pinned && <Pin size={16} color="var(--primary)" />}
      </div>

      <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', alignItems: 'center' }}>
        {doc.reference_number && (
          <button
            className="lv-pill lv-ltr-code"
            style={{ padding: '4px 9px', fontSize: '0.78rem' }}
            onClick={(e) => {
              e.stopPropagation();
              onCopy(doc.reference_number!);
            }}
          >
            {doc.reference_number} <Copy size={12} />
          </button>
        )}
        {doc.expiry_date && days !== null && (
          <span
            className="lv-pill"
            style={{
              padding: '4px 9px',
              fontSize: '0.78rem',
              border: 'none',
              background: days < 0 ? 'var(--danger-bg)' : days <= 45 ? 'var(--warning-bg)' : 'var(--success-bg)',
              color: days < 0 ? 'var(--danger-fg)' : days <= 45 ? 'var(--warning-fg)' : 'var(--success-fg)',
            }}
          >
            <Calendar size={12} />
            {days < 0
              ? t.expiredDaysAgo(Math.abs(days))
              : days <= 45
                ? t.expiresInDays(days)
                : formatCalendarDate(doc.expiry_date, calendar, isPersian)}
          </span>
        )}
        {doc.attachments.length > 0 && (
          <span style={{ fontSize: '0.78rem', color: 'var(--text-muted)', display: 'inline-flex', alignItems: 'center', gap: 4 }}>
            <FileText size={12} /> {formatBytes(doc.attachments[0].byte_size_plaintext)}
          </span>
        )}
      </div>
    </div>
  );
}

function OnboardingView({
  t,
  isPersian,
  defaultCalendar,
  themePref,
  onToggleLang,
  onCycleTheme,
  onChangeCalendar,
  onCreate,
}: {
  t: ReturnType<typeof getMessages>;
  isPersian: boolean;
  defaultCalendar: CalendarOrigin;
  themePref: ThemePreference;
  onToggleLang: () => void;
  onCycleTheme: () => void;
  onChangeCalendar: (c: CalendarOrigin) => void;
  onCreate: (passphrase: string) => Promise<void>;
}) {
  const [stepCreate, setStepCreate] = useState(false);
  const [pass, setPass] = useState('');
  const [confirm, setConfirm] = useState('');
  const [ack, setAck] = useState(false);
  const [err, setErr] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (pass.length < 8) return setErr(t.passphraseTooShort);
    if (pass !== confirm) return setErr(t.passphraseMismatch);
    if (!ack) return setErr(t.zeroRecoveryRequired);
    setErr(null);
    setBusy(true);
    try {
      await onCreate(pass);
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="lv-container" style={{ maxWidth: 680 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <div style={{ width: 40, height: 40, borderRadius: 12, background: 'var(--accent-soft)', color: 'var(--primary)', display: 'grid', placeItems: 'center' }}>
            <Shield size={22} />
          </div>
          <strong style={{ fontSize: '1.2rem' }}>{t.appTitle}</strong>
        </div>
        <div style={{ display: 'flex', gap: 8 }}>
          <button className="lv-pill" onClick={onToggleLang}>
            <Languages size={15} color="var(--primary)" /> {isPersian ? 'EN' : 'فا'}
          </button>
          <button className="lv-pill" onClick={onCycleTheme}>
            {themePref === 'dark' ? <Moon size={15} /> : <Sun size={15} />}
          </button>
        </div>
      </div>

      {!stepCreate ? (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
          <div className="lv-hero">
            <span className="lv-pill" style={{ background: 'var(--surface)', color: 'var(--primary)', marginBottom: 12 }}>
              {t.offlineBadge}
            </span>
            <h1 style={{ margin: '0 0 8px' }}>{t.onboardingTitle}</h1>
            <p style={{ margin: 0, color: 'var(--text-muted)' }}>{t.onboardingSubtitle}</p>
          </div>
          <div className="lv-card">
            <strong>{t.onboardingFeatureCryptoTitle}</strong>
            <div style={{ color: 'var(--text-muted)', fontSize: '0.9rem' }}>{t.onboardingFeatureCryptoDesc}</div>
          </div>
          <div className="lv-card">
            <strong>{t.onboardingFeatureBilingualTitle}</strong>
            <div style={{ color: 'var(--text-muted)', fontSize: '0.9rem' }}>{t.onboardingFeatureBilingualDesc}</div>
          </div>
          <div className="lv-card">
            <strong>{t.onboardingFeatureBrowserTitle}</strong>
            <div style={{ color: 'var(--text-muted)', fontSize: '0.9rem' }}>{t.onboardingFeatureBrowserDesc}</div>
          </div>
          <div className="lv-card" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span>{t.calendarLabel}</span>
            <div style={{ display: 'flex', gap: 8 }}>
              <button
                className="lv-pill"
                style={defaultCalendar === 'jalali' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                onClick={() => onChangeCalendar('jalali')}
              >
                {t.calendarJalali}
              </button>
              <button
                className="lv-pill"
                style={defaultCalendar === 'gregorian' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                onClick={() => onChangeCalendar('gregorian')}
              >
                {t.calendarGregorian}
              </button>
            </div>
          </div>
          <button className="lv-btn-primary" onClick={() => setStepCreate(true)}>
            <Lock size={17} /> {t.onboardingGetStarted}
          </button>
        </div>
      ) : (
        <form className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 14 }} onSubmit={submit}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2 style={{ margin: 0 }}>{t.createVaultTitle}</h2>
            <button type="button" className="lv-btn-outline" onClick={() => setStepCreate(false)}>
              {t.backAction}
            </button>
          </div>
          <div style={{ padding: 12, borderRadius: 14, background: 'var(--warning-bg)', color: 'var(--warning-fg)', fontSize: '0.88rem' }}>
            {t.createVaultSubtitle}
          </div>
          <input
            type="password"
            className="lv-input"
            placeholder={t.passphraseLabel}
            value={pass}
            onChange={(e) => setPass(e.target.value)}
            disabled={busy}
          />
          <input
            type="password"
            className="lv-input"
            placeholder={t.passphraseConfirmLabel}
            value={confirm}
            onChange={(e) => setConfirm(e.target.value)}
            disabled={busy}
          />
          <label style={{ display: 'flex', gap: 10, alignItems: 'flex-start', fontSize: '0.88rem' }}>
            <input type="checkbox" checked={ack} onChange={(e) => setAck(e.target.checked)} disabled={busy} />
            <span>{t.zeroRecoveryAck}</span>
          </label>
          {err && <div style={{ color: 'var(--danger-fg)', fontSize: '0.88rem', fontWeight: 600 }}>{err}</div>}
          <button type="submit" className="lv-btn-primary" disabled={busy}>
            {busy ? t.creatingVaultStatus : t.createVaultButton}
          </button>
        </form>
      )}
    </div>
  );
}

function UnlockView({
  t,
  isPersian,
  themePref,
  onToggleLang,
  onCycleTheme,
  onUnlock,
}: {
  t: ReturnType<typeof getMessages>;
  isPersian: boolean;
  themePref: ThemePreference;
  onToggleLang: () => void;
  onCycleTheme: () => void;
  onUnlock: (pass: string) => Promise<void>;
}) {
  const [pass, setPass] = useState('');
  const [err, setErr] = useState(false);
  const [busy, setBusy] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErr(false);
    setBusy(true);
    try {
      await onUnlock(pass);
    } catch {
      setErr(true);
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="lv-container" style={{ maxWidth: 440, paddingTop: 48 }}>
      <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, marginBottom: 24 }}>
        <button className="lv-pill" onClick={onToggleLang}>
          <Languages size={15} color="var(--primary)" /> {isPersian ? 'EN' : 'فا'}
        </button>
        <button className="lv-pill" onClick={onCycleTheme}>
          {themePref === 'dark' ? <Moon size={15} /> : <Sun size={15} />}
        </button>
      </div>
      <form className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 14, textAlign: 'center' }} onSubmit={submit}>
        <div style={{ width: 64, height: 64, marginInline: 'auto', borderRadius: 20, background: 'var(--accent-soft)', color: 'var(--primary)', display: 'grid', placeItems: 'center' }}>
          <Lock size={28} />
        </div>
        <h2 style={{ margin: 0 }}>{t.unlockTitle}</h2>
        <p style={{ margin: 0, color: 'var(--text-muted)', fontSize: '0.92rem' }}>{t.unlockSubtitle}</p>
        <input
          type="password"
          className="lv-input"
          placeholder={t.passphraseLabel}
          value={pass}
          onChange={(e) => setPass(e.target.value)}
          disabled={busy}
        />
        {err && <div style={{ color: 'var(--danger-fg)', fontSize: '0.88rem', fontWeight: 600 }}>{t.unlockWrongPassphrase}</div>}
        <button type="submit" className="lv-btn-primary" disabled={busy}>
          {t.unlockButton}
        </button>
      </form>
    </div>
  );
}

function ImportModal({
  t,
  isPersian,
  categories,
  defaultCalendar,
  initialCategoryId,
  onClose,
  onSave,
}: {
  t: ReturnType<typeof getMessages>;
  isPersian: boolean;
  categories: CategoryRecord[];
  defaultCalendar: CalendarOrigin;
  initialCategoryId: string;
  onClose: () => void;
  onSave: (input: {
    title: string;
    categoryId: string;
    owner: string;
    referenceNumber: string;
    expiryDate: CalendarDateValue | null;
    tags: string[];
    notes: string;
    isPinned: boolean;
    fileName?: string;
    mimeType?: string;
    fileBytes?: Uint8Array;
  }) => Promise<void>;
}) {
  const [title, setTitle] = useState('');
  const [categoryId, setCategoryId] = useState(initialCategoryId);
  const [owner, setOwner] = useState(isPersian ? 'خودم' : 'Self');
  const [referenceNumber, setReferenceNumber] = useState('');
  const [cal, setCal] = useState<CalendarOrigin>(defaultCalendar);
  const [useExpiry, setUseExpiry] = useState(false);
  const [gregIso, setGregIso] = useState(() => {
    const dt = new Date(Date.now() + 365 * 86400000);
    return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}-${String(dt.getDate()).padStart(2, '0')}`;
  });
  const initJ = gregorianIsoToJalali(gregIso);
  const [jy, setJy] = useState(initJ.year);
  const [jm, setJm] = useState(initJ.month);
  const [jd, setJd] = useState(initJ.day);
  const [tagsRaw, setTagsRaw] = useState('');
  const [notes, setNotes] = useState('');
  const [isPinned, setIsPinned] = useState(false);
  const [fileName, setFileName] = useState<string | undefined>();
  const [mimeType, setMimeType] = useState<string | undefined>();
  const [fileBytes, setFileBytes] = useState<Uint8Array | undefined>();
  const [err, setErr] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);
  const { isClosing, requestClose } = useAnimatedModalClose(onClose);

  const handleFile = async (file: File | undefined) => {
    if (!file) return;
    const bytes = new Uint8Array(await file.arrayBuffer());
    setFileName(file.name);
    setMimeType(file.type || 'application/octet-stream');
    setFileBytes(bytes);
    if (!title.trim()) {
      setTitle(file.name.replace(/\.[^.]+$/, ''));
    }
  };

  const maxJDays = daysInJalaliMonth(jy, jm);
  const safeJd = Math.min(jd, maxJDays);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return setErr(t.fieldTitleRequired);
    setSaving(true);
    try {
      const expiryDate: CalendarDateValue | null = !useExpiry
        ? null
        : cal === 'jalali'
          ? { iso_date: jalaliToGregorianIso(jy, jm, safeJd), calendar_origin: 'jalali' }
          : { iso_date: gregIso, calendar_origin: 'gregorian' };
      await onSave({
        title: title.trim(),
        categoryId,
        owner: owner.trim() || 'Self',
        referenceNumber: referenceNumber.trim(),
        expiryDate,
        tags: tagsRaw
          .split(/[,،]/)
          .map((s) => s.trim())
          .filter(Boolean),
        notes: notes.trim(),
        isPinned,
        fileName,
        mimeType,
        fileBytes,
      });
      requestClose();
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className={`lv-modal-backdrop${isClosing ? ' is-closing' : ''}`} onClick={() => requestClose()}>
      <form
        className={`lv-modal${isClosing ? ' is-closing' : ''}`}
        role="dialog"
        aria-modal="true"
        aria-label={t.importModalTitle}
        style={{ display: 'flex', flexDirection: 'column', gap: 12 }}
        onClick={(e) => e.stopPropagation()}
        onSubmit={submit}
      >
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h3 style={{ margin: 0 }}>{t.importModalTitle}</h3>
          <button type="button" autoFocus className="lv-pill" onClick={() => requestClose()}>
            <X size={16} />
          </button>
        </div>

        <label
          className="lv-card lv-card-interactive"
          style={{ textAlign: 'center', borderStyle: 'dashed', cursor: 'pointer', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6 }}
          onDragOver={(e) => e.preventDefault()}
          onDrop={(e) => {
            e.preventDefault();
            handleFile(e.dataTransfer.files[0]);
          }}
        >
          <Upload size={20} color="var(--primary)" />
          <span style={{ fontWeight: 600 }}>{t.pickFileButton}</span>
          <span style={{ fontSize: '0.82rem', color: 'var(--text-muted)' }}>
            {fileName && fileBytes ? `${fileName} (${formatBytes(fileBytes.length)})` : t.noFileSelected}
          </span>
          <input
            type="file"
            accept=".pdf,image/jpeg,image/png,image/webp"
            className="lv-file-input"
            onChange={(e) => handleFile(e.target.files?.[0])}
          />
        </label>

        <input className="lv-input" placeholder={t.fieldTitle} value={title} onChange={(e) => setTitle(e.target.value)} />
        {err && <div style={{ color: 'var(--danger-fg)', fontSize: '0.84rem' }}>{err}</div>}

        <select className="lv-input" value={categoryId} onChange={(e) => setCategoryId(e.target.value)}>
          {categories.map((c) => (
            <option key={c.category_id} value={c.category_id}>
              {isPersian ? c.name_fa : c.name_en}
            </option>
          ))}
        </select>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          <input className="lv-input" placeholder={t.fieldOwner} value={owner} onChange={(e) => setOwner(e.target.value)} />
          <input
            className="lv-input lv-ltr-code"
            placeholder={t.fieldReferenceNumber}
            value={referenceNumber}
            onChange={(e) => setReferenceNumber(e.target.value)}
          />
        </div>

        <div className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <label style={{ display: 'flex', alignItems: 'center', gap: 8, fontWeight: 600 }}>
              <input type="checkbox" checked={useExpiry} onChange={(e) => setUseExpiry(e.target.checked)} />
              {t.fieldExpiryDate}
            </label>
            <div style={{ display: 'flex', gap: 6 }}>
              <button
                type="button"
                className="lv-pill"
                style={cal === 'jalali' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                onClick={() => setCal('jalali')}
              >
                {t.calendarJalali}
              </button>
              <button
                type="button"
                className="lv-pill"
                style={cal === 'gregorian' ? { background: 'var(--accent-soft)', color: 'var(--primary)' } : undefined}
                onClick={() => setCal('gregorian')}
              >
                {t.calendarGregorian}
              </button>
            </div>
          </div>
          {useExpiry &&
            (cal === 'jalali' ? (
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1.6fr 1fr', gap: 8 }}>
                <select className="lv-input" value={jy} onChange={(e) => setJy(Number(e.target.value))}>
                  {Array.from({ length: 71 }, (_, i) => 1380 + i).map((y) => (
                    <option key={y} value={y}>
                      {isPersian ? toPersianDigits(String(y)) : y}
                    </option>
                  ))}
                </select>
                <select className="lv-input" value={jm} onChange={(e) => setJm(Number(e.target.value))}>
                  {(isPersian ? PERSIAN_MONTH_NAMES : ENGLISH_JALALI_MONTH_NAMES).map((name, i) => (
                    <option key={name} value={i + 1}>
                      {name}
                    </option>
                  ))}
                </select>
                <select className="lv-input" value={safeJd} onChange={(e) => setJd(Number(e.target.value))}>
                  {Array.from({ length: maxJDays }, (_, i) => i + 1).map((d) => (
                    <option key={d} value={d}>
                      {isPersian ? toPersianDigits(String(d)) : d}
                    </option>
                  ))}
                </select>
              </div>
            ) : (
              <input type="date" className="lv-input" value={gregIso} onChange={(e) => setGregIso(e.target.value)} />
            ))}
        </div>

        <input className="lv-input" placeholder={t.fieldTags} value={tagsRaw} onChange={(e) => setTagsRaw(e.target.value)} />
        <textarea className="lv-input lv-bidi-plain" rows={2} placeholder={t.fieldNotes} value={notes} onChange={(e) => setNotes(e.target.value)} />
        <label style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <input type="checkbox" checked={isPinned} onChange={(e) => setIsPinned(e.target.checked)} />
          <span>{t.fieldPinDocument}</span>
        </label>

        <button type="submit" className="lv-btn-primary" disabled={saving}>
          {t.saveDocumentButton}
        </button>
      </form>
    </div>
  );
}

function DetailModal({
  t,
  doc,
  category,
  isPersian,
  onClose,
  onVerifyAttachment,
  onDelete,
}: {
  t: ReturnType<typeof getMessages>;
  doc: DocumentRecord;
  category: CategoryRecord;
  isPersian: boolean;
  onClose: () => void;
  onVerifyAttachment: (att: DocumentRecord['attachments'][number]) => Promise<Uint8Array>;
  onDelete: () => Promise<void>;
}) {
  const [verifyMsg, setVerifyMsg] = useState<string | null>(null);
  const { isClosing, requestClose } = useAnimatedModalClose(onClose);

  return (
    <div className={`lv-modal-backdrop${isClosing ? ' is-closing' : ''}`} onClick={() => requestClose()}>
      <div
        className={`lv-modal${isClosing ? ' is-closing' : ''}`}
        role="dialog"
        aria-modal="true"
        aria-label={doc.title}
        style={{ display: 'flex', flexDirection: 'column', gap: 14 }}
        onClick={(e) => e.stopPropagation()}
      >
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div>
            <h3 className="lv-bidi-plain" style={{ margin: 0 }}>{doc.title}</h3>
            <div style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>
              {isPersian ? category.name_fa : category.name_en} • {doc.owner_label}
            </div>
          </div>
          <button autoFocus className="lv-pill" onClick={() => requestClose()}>
            <X size={16} />
          </button>
        </div>

        {doc.reference_number && (
          <div>
            <span className="lv-pill lv-ltr-code">{doc.reference_number}</span>
          </div>
        )}

        {doc.expiry_date && (
          <div className="lv-card">
            <div style={{ fontSize: '0.82rem', color: 'var(--text-muted)' }}>{t.fieldExpiryDate}</div>
            <div style={{ fontWeight: 600 }}>
              {formatCalendarDate(doc.expiry_date, 'jalali', isPersian)} •{' '}
              {formatCalendarDate(doc.expiry_date, 'gregorian', isPersian)}
            </div>
          </div>
        )}

        {doc.notes && <div className="lv-card lv-bidi-plain">{doc.notes}</div>}

        {doc.attachments.map((att) => (
          <div key={att.attachment_id} className="lv-card" style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div>
              {att.original_filename} ({formatBytes(att.byte_size_plaintext)})
            </div>
            <button
              className="lv-btn-outline"
              onClick={async () => {
                const bytes = await onVerifyAttachment(att);
                setVerifyMsg(t.integrityOk(bytes.length));
              }}
            >
              {t.verifyIntegrity}
            </button>
            {verifyMsg && <div style={{ color: 'var(--success-fg)', fontSize: '0.85rem', fontWeight: 600 }}>{verifyMsg}</div>}
          </div>
        ))}

        <button
          className="lv-btn-outline"
          style={{ color: 'var(--danger-fg)' }}
          onClick={() => {
            if (window.confirm(t.deleteConfirm)) {
              requestClose(() => {
                void onDelete();
              });
            }
          }}
        >
          <Trash2 size={16} /> {t.deleteDocument}
        </button>
      </div>
    </div>
  );
}
