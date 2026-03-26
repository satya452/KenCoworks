export type SpaceType = 'desk' | 'meeting_room' | 'private_cabin';

export interface Space {
  id: string;
  name: string;
  type: SpaceType;
  hourly_price: number;
  capacity: number;
  amenities: string[];
  description: string;
  image_url: string;
  gallery?: string[];
}

export interface User {
  id: string;
  email: string;
  name: string;
  role: 'admin' | 'member';
}

export interface Booking {
  id: string;
  user_id?: string;
  space_id: string;
  start_time: string; // ISO String
  end_time: string; // ISO String
  total_amount: number;
  status: 'paid' | 'cancelled' | 'pending' | 'confirmed';
  created_at: string;
  user_name?: string;
  user_email?: string;
}

export interface TemporaryReservation {
  id: string;
  user_id: string;
  space_id: string;
  start_time: string;
  end_time: string;
  expires_at: number; // Timestamp
}