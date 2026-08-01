import { colors } from './colors'
import { radius } from './radius'
import { shadow } from './shadow'
import { spacing } from './spacing'
import { typography } from './typography'

export const theme = {
  colors,
  spacing,
  radius,
  shadow,
  typography,
} as const

export type ThemeTokens = typeof theme
export { colors, radius, shadow, spacing, typography }
