export interface DatabaseUser {
  id: string
  created_at?: string
  updated_at?: string
}

export interface DatabaseProfile extends DatabaseUser {
  full_name?: string | null
  avatar_url?: string | null
}

export interface DatabaseCompany extends DatabaseUser {
  name?: string | null
  slug?: string | null
}

export interface DatabaseJob extends DatabaseUser {
  title?: string | null
  company_id?: string | null
  location?: string | null
  description?: string | null
}
