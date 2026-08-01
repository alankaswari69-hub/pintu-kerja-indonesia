import { type HTMLAttributes } from 'react'

export interface AvatarProps extends HTMLAttributes<HTMLDivElement> {
  src?: string
  alt?: string
  name?: string
  size?: 'sm' | 'md' | 'lg'
}

const sizeClasses: Record<NonNullable<AvatarProps['size']>, string> = {
  sm: 'h-8 w-8 text-xs',
  md: 'h-10 w-10 text-sm',
  lg: 'h-14 w-14 text-base',
}

function Avatar({ src, alt = '', name = 'User', size = 'md', className = '', ...props }: AvatarProps) {
  const initials = name
    .split(' ')
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? '')
    .join('')

  return (
    <div className={`inline-flex items-center justify-center overflow-hidden rounded-full bg-slate-200 text-slate-700 dark:bg-slate-700 dark:text-slate-100 ${sizeClasses[size]} ${className}`.trim()} {...props}>
      {src ? <img src={src} alt={alt} className="h-full w-full object-cover" /> : <span className="font-semibold">{initials}</span>}
    </div>
  )
}

export default Avatar
