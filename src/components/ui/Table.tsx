import { type HTMLAttributes, type ReactNode } from 'react'

export interface TableProps extends HTMLAttributes<HTMLTableElement> {
  headers: ReactNode[]
  rows: ReactNode[][]
}

function Table({ headers, rows, className = '', ...props }: TableProps) {
  return (
    <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white dark:border-slate-700 dark:bg-slate-900">
      <table className={`min-w-full divide-y divide-slate-200 text-sm dark:divide-slate-700 ${className}`.trim()} {...props}>
        <thead className="bg-slate-50 dark:bg-slate-800">
          <tr>
            {headers.map((header, index) => (
              <th key={index} className="px-4 py-3 text-left font-semibold text-slate-700 dark:text-slate-200">
                {header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-200 dark:divide-slate-700">
          {rows.map((row, rowIndex) => (
            <tr key={rowIndex} className="bg-white dark:bg-slate-900">
              {row.map((cell, cellIndex) => (
                <td key={`${rowIndex}-${cellIndex}`} className="px-4 py-3 text-slate-600 dark:text-slate-400">
                  {cell}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export default Table
