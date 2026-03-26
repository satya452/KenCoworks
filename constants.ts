import { Space } from './types';

export const SEED_SPACES: Space[] = [
  {
    id: 'conf-1',
    name: 'Conference Room Alpha',
    type: 'meeting_room',
    hourly_price: 500,
    capacity: 12,
    amenities: ['AI-powered Touch TV', 'Video Conferencing', 'High-fidelity speakers'],
    description: 'Perfect for board meetings and high-stakes presentations.',
    image_url: '/images/conference_main.jpg',
    gallery: ['/images/conference_main.jpg'],
  },
  {
    id: 'cabin-4-1',
    name: 'Private Cabin (4 Seater)',
    type: 'private_cabin',
    hourly_price: 400, // Calculated pro-rata estimation for demo
    capacity: 4,
    amenities: ['Secured authorized entry', 'Sound-proofing', 'Ergonomic Chairs'],
    description: 'A quiet space for small teams to focus.',
    image_url: '/images/spaces/cabin_4.jpg'
  },
  {
    id: 'cabin-6-1',
    name: 'Private Cabin (6 Seater)',
    type: 'private_cabin',
    hourly_price: 600,
    capacity: 6,
    amenities: ['Whiteboard', 'LAN ports', 'Natural Light'],
    description: 'Ideal for project war rooms.',
    image_url: '/images/spaces/cabin_6.jpg'
  },
  {
    id: 'cabin-3-1',
    name: 'Private Cabin (3 Seater)',
    type: 'private_cabin',
    hourly_price: 300,
    capacity: 3,
    amenities: ['Privacy Glass', 'Lockable storage'],
    description: 'Compact private office for startups.',
    image_url: '/images/spaces/cabin_3.jpg'
  },
  {
    id: 'cabin-8-1',
    name: 'Private Cabin (8 Seater)',
    type: 'private_cabin',
    hourly_price: 800,
    capacity: 8,
    amenities: ['Executive interior', 'Dedicated AC control'],
    description: 'Premium suite for larger teams.',
    image_url: '/images/spaces/cabin_8.jpg'
  },
  {
    id: 'lounge-hightop',
    name: 'common desk space',
    type: 'desk',
    hourly_price: 100,
    capacity: 1,
    amenities: ['Standing desk option', 'High-speed Wi-Fi'],
    description: 'For quick tasks and standing meetings.',
    image_url: '/images/spaces/common_desk.jpg'
  }
];

export const CONTACT_INFO = {
  address: "3rd Floor, Aarthi Towers, 17, Anbu Nagar Perumalpuram, Tirunelveli, Tamil Nadu 627007",
  phone: "+91 70947 52440",
  email: "dayainfraa@gmail.com",
  companyName: "Daya Infraa"
};