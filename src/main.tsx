import React, { useEffect, useMemo, useRef, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  BarChart3,
  Bell,
  CalendarDays,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  CreditCard,
  Home,
  Pencil,
  Plus,
  Search,
  Settings,
  SlidersHorizontal,
  WalletCards,
  X,
} from "lucide-react";
import "./styles.css";

type Category = "影音" | "效率" | "学习" | "云服务" | "生活";
type Cycle = "月付" | "年付";
type Tab = "总览" | "日历" | "洞察" | "设置";

type Subscription = {
  id: number;
  name: string;
  category: Category;
  cycle: Cycle;
  price: number;
  renewalDay: number;
  color: string;
  active: boolean;
};

const categories: Array<"全部" | Category> = ["全部", "影音", "效率", "学习", "云服务", "生活"];
const monthNames = ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"];

const initialSubscriptions: Subscription[] = [
  { id: 1, name: "Netflix", category: "影音", cycle: "月付", price: 89, renewalDay: 16, color: "#E50914", active: true },
  { id: 2, name: "Notion AI", category: "效率", cycle: "月付", price: 74, renewalDay: 21, color: "#111827", active: true },
  { id: 3, name: "iCloud+", category: "云服务", cycle: "月付", price: 21, renewalDay: 10, color: "#2563EB", active: true },
  { id: 4, name: "ChatGPT", category: "学习", cycle: "月付", price: 145, renewalDay: 27, color: "#10A37F", active: true },
  { id: 5, name: "Keep", category: "生活", cycle: "年付", price: 18, renewalDay: 5, color: "#FF7A1A", active: false },
];

const yuan = new Intl.NumberFormat("zh-CN", {
  style: "currency",
  currency: "CNY",
  maximumFractionDigits: 0,
});

function App() {
  const [subscriptions, setSubscriptions] = useState(initialSubscriptions);
  const [filter, setFilter] = useState<(typeof categories)[number]>("全部");
  const [query, setQuery] = useState("");
  const [budget, setBudget] = useState(420);
  const [editing, setEditing] = useState<Subscription | null>(null);
  const [monthPickerOpen, setMonthPickerOpen] = useState(false);
  const [selectedMonth, setSelectedMonth] = useState({ year: 2026, month: 5 });
  const [darkMode, setDarkMode] = useState(false);
  const [tab, setTab] = useState<Tab>("总览");
  const contentRef = useRef<HTMLDivElement | null>(null);

  const activeSubscriptions = subscriptions.filter((item) => item.active);
  const monthlyTotal = activeSubscriptions.reduce((sum, item) => sum + item.price, 0);
  const budgetRate = Math.min(100, Math.round((monthlyTotal / budget) * 100));

  const upcoming = useMemo(() => {
    const today = new Date().getDate();
    return activeSubscriptions
      .map((item) => ({ ...item, daysLeft: (item.renewalDay - today + 31) % 31 }))
      .sort((a, b) => a.daysLeft - b.daysLeft)[0];
  }, [activeSubscriptions]);

  const filteredSubscriptions = subscriptions.filter((item) => {
    const matchesCategory = filter === "全部" || item.category === filter;
    const matchesQuery = item.name.toLowerCase().includes(query.trim().toLowerCase());
    return matchesCategory && matchesQuery;
  });

  const renewalSchedule = [...subscriptions].sort((a, b) => a.renewalDay - b.renewalDay);
  const categoryTotals = categories.slice(1).map((category) => ({
    category,
    total: activeSubscriptions.filter((item) => item.category === category).reduce((sum, item) => sum + item.price, 0),
  }));
  const monthLabel = `${selectedMonth.year} 年 ${selectedMonth.month} 月`;

  useEffect(() => {
    contentRef.current?.scrollTo({ top: 0, behavior: "smooth" });
  }, [tab]);

  function saveSubscription(next: Subscription) {
    setSubscriptions((current) => {
      const exists = current.some((item) => item.id === next.id);
      return exists ? current.map((item) => (item.id === next.id ? next : item)) : [next, ...current];
    });
    setEditing(null);
  }

  return (
    <main className="app-shell" data-theme={darkMode ? "dark" : "light"}>
      <section className="phone-frame" aria-label="RenewList mobile app">
        <div className="screen-content" ref={contentRef}>
          <header className="topbar">
            <div>
              <p className="eyebrow">RenewList</p>
              <button className="month-button" type="button" aria-label="选择月份" onClick={() => setMonthPickerOpen(true)}>
                {monthLabel}
                <ChevronDown size={18} />
              </button>
            </div>
            <button className="icon-button" type="button" aria-label="通知">
              <Bell size={20} />
            </button>
          </header>

          <section className="summary-panel">
            <div className="summary-heading">
              <span>本月订阅花销</span>
              <button className="ghost-button" type="button" onClick={() => setBudget((value) => value + 20)}>
                <SlidersHorizontal size={16} />
                预算 {yuan.format(budget)}
              </button>
            </div>
            <strong>{yuan.format(monthlyTotal)}</strong>
            <div className="progress-row">
              <div className="progress-track">
                <span style={{ width: `${budgetRate}%` }} />
              </div>
              <small>{budgetRate}%</small>
            </div>
            {upcoming && (
              <div className="renewal-strip">
                <CalendarDays size={18} />
                <span>
                  最近续费：{upcoming.name}，{upcoming.daysLeft === 0 ? "今天" : `${upcoming.daysLeft} 天后`}
                </span>
              </div>
            )}
          </section>

          {tab === "总览" && (
            <OverviewView
              filter={filter}
              filteredSubscriptions={filteredSubscriptions}
              query={query}
              setEditing={setEditing}
              setFilter={setFilter}
              setQuery={setQuery}
            />
          )}

          {tab === "日历" && <CalendarView renewalSchedule={renewalSchedule} selectedMonth={selectedMonth.month} />}

          {tab === "洞察" && <InsightsView budget={budget} budgetRate={budgetRate} categoryTotals={categoryTotals} monthlyTotal={monthlyTotal} />}

          {tab === "设置" && (
            <SettingsView
              budget={budget}
              darkMode={darkMode}
              setBudget={setBudget}
              setDarkMode={setDarkMode}
              subscriptions={subscriptions}
            />
          )}
        </div>

        {tab === "总览" && (
          <button
            className="fab"
            type="button"
            aria-label="添加订阅"
            onClick={() =>
              setEditing({
                id: Date.now(),
                name: "",
                category: "影音",
                cycle: "月付",
                price: 30,
                renewalDay: 15,
                color: "#2563EB",
                active: true,
              })
            }
          >
            <Plus size={24} />
          </button>
        )}

        <nav className="bottom-nav" aria-label="底部导航">
          {[
            ["总览", Home],
            ["日历", CalendarDays],
            ["洞察", BarChart3],
            ["设置", Settings],
          ].map(([label, Icon]) => (
            <button className={tab === label ? "nav-item active" : "nav-item"} key={label as string} type="button" onClick={() => setTab(label as Tab)}>
              <Icon size={20} />
              <span>{label as string}</span>
            </button>
          ))}
        </nav>
      </section>

      {editing && <SubscriptionSheet subscription={editing} onClose={() => setEditing(null)} onSave={saveSubscription} />}
      {monthPickerOpen && (
        <MonthPickerSheet
          selectedMonth={selectedMonth}
          onClose={() => setMonthPickerOpen(false)}
          onSelect={(nextMonth) => {
            setSelectedMonth(nextMonth);
            setMonthPickerOpen(false);
          }}
        />
      )}
    </main>
  );
}

function OverviewView({
  filter,
  filteredSubscriptions,
  query,
  setEditing,
  setFilter,
  setQuery,
}: {
  filter: (typeof categories)[number];
  filteredSubscriptions: Subscription[];
  query: string;
  setEditing: (subscription: Subscription) => void;
  setFilter: (category: (typeof categories)[number]) => void;
  setQuery: (query: string) => void;
}) {
  return (
    <section className="tab-content">
      <section className="toolbar" aria-label="搜索和筛选">
        <label className="search-field">
          <Search size={18} />
          <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="搜索订阅" />
        </label>
        <button className="icon-button" type="button" aria-label="筛选">
          <SlidersHorizontal size={19} />
        </button>
      </section>

      <nav className="chips" aria-label="分类">
        {categories.map((item) => (
          <button className={item === filter ? "chip active" : "chip"} key={item} type="button" onClick={() => setFilter(item)}>
            {item}
          </button>
        ))}
      </nav>

      <section className="list-heading">
        <h1>订阅列表</h1>
        <span>{filteredSubscriptions.length} 项</span>
      </section>

      <section className="subscription-list">
        {filteredSubscriptions.map((item) => (
          <SubscriptionCard item={item} key={item.id} onEdit={setEditing} />
        ))}
      </section>
    </section>
  );
}

function SubscriptionCard({ item, onEdit }: { item: Subscription; onEdit: (subscription: Subscription) => void }) {
  return (
    <article className={!item.active ? "subscription-card paused" : "subscription-card"}>
      <div className="logo-mark" style={{ background: item.color }}>
        {item.name.slice(0, 1)}
      </div>
      <div className="subscription-copy">
        <div className="name-row">
          <h2>{item.name}</h2>
          <span className={item.active ? "status-chip active" : "status-chip"}>{item.active ? "自动续费" : "已暂停"}</span>
        </div>
        <p>
          {item.category} · {item.cycle} · 每月 {item.renewalDay} 日
        </p>
      </div>
      <div className="amount-column">
        <strong>{yuan.format(item.price)}</strong>
        <button className="tiny-button" type="button" onClick={() => onEdit(item)} aria-label={`编辑 ${item.name}`}>
          <Pencil size={15} />
        </button>
      </div>
    </article>
  );
}

function CalendarView({ renewalSchedule, selectedMonth }: { renewalSchedule: Subscription[]; selectedMonth: number }) {
  return (
    <section className="tab-content view-stack">
      <section className="view-heading">
        <h1>续费日历</h1>
        <span>按日期排序</span>
      </section>
      <div className="calendar-list">
        {renewalSchedule.map((item) => (
          <article className="calendar-row" key={item.id}>
            <div className="date-box">
              <span>{selectedMonth}月</span>
              <strong>{item.renewalDay}</strong>
            </div>
            <div className="calendar-copy">
              <h2>{item.name}</h2>
              <p>{item.active ? `${item.category} · ${item.cycle}` : "已暂停，不计入本月预算"}</p>
            </div>
            <strong>{yuan.format(item.price)}</strong>
          </article>
        ))}
      </div>
    </section>
  );
}

function MonthPickerSheet({
  selectedMonth,
  onClose,
  onSelect,
}: {
  selectedMonth: { year: number; month: number };
  onClose: () => void;
  onSelect: (month: { year: number; month: number }) => void;
}) {
  const [displayYear, setDisplayYear] = useState(selectedMonth.year);

  return (
    <div className="sheet-backdrop" role="dialog" aria-modal="true" aria-label="选择月份">
      <section className="sheet month-sheet">
        <div className="sheet-header">
          <div>
            <p className="eyebrow">账单月份</p>
            <h2>选择月份</h2>
          </div>
          <button className="icon-button" type="button" aria-label="关闭月份选择" onClick={onClose}>
            <X size={20} />
          </button>
        </div>

        <div className="year-switcher">
          <button className="icon-button" type="button" aria-label="上一年" onClick={() => setDisplayYear((year) => year - 1)}>
            <ChevronLeft size={20} />
          </button>
          <strong>{displayYear} 年</strong>
          <button className="icon-button" type="button" aria-label="下一年" onClick={() => setDisplayYear((year) => year + 1)}>
            <ChevronRight size={20} />
          </button>
        </div>

        <div className="month-grid">
          {monthNames.map((label, index) => {
            const month = index + 1;
            const isActive = displayYear === selectedMonth.year && month === selectedMonth.month;

            return (
              <button
                className={isActive ? "month-option active" : "month-option"}
                type="button"
                key={label}
                onClick={() => onSelect({ year: displayYear, month })}
              >
                {label}
              </button>
            );
          })}
        </div>
      </section>
    </div>
  );
}

function InsightsView({
  budget,
  budgetRate,
  categoryTotals,
  monthlyTotal,
}: {
  budget: number;
  budgetRate: number;
  categoryTotals: Array<{ category: Category; total: number }>;
  monthlyTotal: number;
}) {
  const topTotal = Math.max(...categoryTotals.map((item) => item.total), 1);

  return (
    <section className="tab-content view-stack">
      <section className="view-heading">
        <h1>花费洞察</h1>
        <span>{budgetRate}% 预算使用</span>
      </section>
      <section className="metric-grid">
        <div className="metric-card">
          <span>平均每项</span>
          <strong>{yuan.format(monthlyTotal / Math.max(categoryTotals.filter((item) => item.total > 0).length, 1))}</strong>
        </div>
        <div className="metric-card">
          <span>剩余额度</span>
          <strong>{yuan.format(Math.max(budget - monthlyTotal, 0))}</strong>
        </div>
      </section>
      <section className="insight-panel">
        <h2>分类占比</h2>
        {categoryTotals.map((item) => (
          <div className="bar-row" key={item.category}>
            <span>{item.category}</span>
            <div className="bar-track">
              <i style={{ width: `${Math.round((item.total / topTotal) * 100)}%` }} />
            </div>
            <strong>{yuan.format(item.total)}</strong>
          </div>
        ))}
      </section>
    </section>
  );
}

function SettingsView({
  budget,
  darkMode,
  setBudget,
  setDarkMode,
  subscriptions,
}: {
  budget: number;
  darkMode: boolean;
  setBudget: React.Dispatch<React.SetStateAction<number>>;
  setDarkMode: React.Dispatch<React.SetStateAction<boolean>>;
  subscriptions: Subscription[];
}) {
  const activeCount = subscriptions.filter((item) => item.active).length;

  return (
    <section className="tab-content view-stack">
      <section className="view-heading">
        <h1>设置</h1>
        <span>{activeCount} 个启用中</span>
      </section>
      <section className="settings-panel">
        <button className="setting-row" type="button" onClick={() => setBudget((value) => value + 20)}>
          <span>月度预算</span>
          <strong>{yuan.format(budget)}</strong>
        </button>
        <button className="setting-row" type="button">
          <span>续费提醒</span>
          <strong>提前 3 天</strong>
        </button>
        <button className="setting-row" type="button">
          <span>默认货币</span>
          <strong>CNY</strong>
        </button>
        <button className="setting-row" type="button" onClick={() => setDarkMode((value) => !value)} aria-pressed={darkMode}>
          <span>深色模式</span>
          <span className={darkMode ? "switch-control active" : "switch-control"} aria-hidden="true">
            <i />
          </span>
        </button>
      </section>
    </section>
  );
}

function SubscriptionSheet({
  subscription,
  onClose,
  onSave,
}: {
  subscription: Subscription;
  onClose: () => void;
  onSave: (subscription: Subscription) => void;
}) {
  const [draft, setDraft] = useState(subscription);

  return (
    <div className="sheet-backdrop" role="dialog" aria-modal="true" aria-label="订阅详情">
      <form
        className="sheet"
        onSubmit={(event) => {
          event.preventDefault();
          onSave({ ...draft, name: draft.name.trim() || "新订阅" });
        }}
      >
        <div className="sheet-header">
          <div>
            <p className="eyebrow">订阅详情</p>
            <h2>{subscription.name ? "编辑订阅" : "添加订阅"}</h2>
          </div>
          <button className="icon-button" type="button" aria-label="关闭" onClick={onClose}>
            <X size={20} />
          </button>
        </div>

        <label className="field">
          <span>名称</span>
          <input value={draft.name} onChange={(event) => setDraft({ ...draft, name: event.target.value })} placeholder="例如 Spotify" />
        </label>

        <div className="field-grid">
          <label className="field">
            <span>金额</span>
            <input
              min="0"
              type="number"
              value={draft.price}
              onChange={(event) => setDraft({ ...draft, price: Number(event.target.value) })}
            />
          </label>
          <label className="field">
            <span>续费日</span>
            <input
              min="1"
              max="31"
              type="number"
              value={draft.renewalDay}
              onChange={(event) => setDraft({ ...draft, renewalDay: Number(event.target.value) })}
            />
          </label>
        </div>

        <label className="field">
          <span>分类</span>
          <select value={draft.category} onChange={(event) => setDraft({ ...draft, category: event.target.value as Category })}>
            {categories.slice(1).map((item) => (
              <option key={item}>{item}</option>
            ))}
          </select>
        </label>

        <button className={draft.active ? "toggle-row enabled" : "toggle-row"} type="button" onClick={() => setDraft({ ...draft, active: !draft.active })}>
          <span>{draft.active ? <Check size={18} /> : <CreditCard size={18} />}</span>
          {draft.active ? "当前启用自动续费记录" : "当前已暂停，不计入本月"}
        </button>

        <button className="primary-button" type="submit">
          <WalletCards size={20} />
          保存订阅
        </button>
      </form>
    </div>
  );
}

createRoot(document.getElementById("root")!).render(<App />);
