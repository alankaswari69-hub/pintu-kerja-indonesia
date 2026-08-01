import { Children, isValidElement, type ReactNode, useState } from 'react'

export interface TabsProps {
  children: ReactNode
  defaultIndex?: number
}

export interface TabItemProps {
  label: ReactNode
  children?: ReactNode
}

function TabItem(_props: TabItemProps) {
  return null
}

function Tabs({ children, defaultIndex = 0 }: TabsProps) {
  const items = Children.toArray(children).filter(isValidElement) as Array<React.ReactElement<TabItemProps>>
  const [activeIndex, setActiveIndex] = useState(defaultIndex)

  return (
    <div>
      <div role="tablist" aria-orientation="horizontal" className="flex gap-2 border-b border-slate-200 pb-3 dark:border-slate-700">
        {items.map((item, index) => (
          <button
            key={index}
            role="tab"
            aria-selected={activeIndex === index}
            className={`rounded-lg px-3 py-2 text-sm font-medium ${activeIndex === index ? 'bg-sky-600 text-white' : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800'}`.trim()}
            onClick={() => setActiveIndex(index)}
          >
            {item.props.label}
          </button>
        ))}
      </div>
      <div className="pt-4">{items[activeIndex]?.props.children}</div>
    </div>
  )
}

Tabs.TabItem = TabItem

export default Tabs
