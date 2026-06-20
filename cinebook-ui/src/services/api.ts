import axios from 'axios';

// ── Types ─────────────────────────────────────────────────
export interface Movie {
  id: number;
  title: string;
  description: string;
  genre: string;
  rating: number;
  imageUrl?: string;
  releaseYear?: number;
  durationMinutes?: number;
}

export interface Theatre {
  id: number;
  name: string;
  location: string;
  totalScreens?: number;
}

export interface Screen {
  id: number;
  name: string;
  totalSeats: number;
}

export interface Show {
  id: number;
  movie: Movie;
  screen: Screen;
  showDate: string;
  showTime: string;
  price: number;
}

export interface Seat {
  id: number;
  seatLabel: string;
  seatType: string;
}

export interface Booking {
  id: number;
  show: Show;
  totalAmount: number;
  status: string;
  bookingTime: string;
  seats: Seat[];
}

export interface LoginResponse {
  token: string;
  email: string;
  name: string;
  role: string;
}

// ── Axios instance ────────────────────────────────────────
const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || '',
  headers: { 'Content-Type': 'application/json' },
});

// Attach JWT token to every request automatically
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('authToken');
  if (token) {
    config.headers = config.headers ?? {};
    config.headers['Authorization'] = `Bearer ${token}`;
  }
  return config;
});

// Global response interceptor
api.interceptors.response.use(
  (response) => response,
  (error) => {
    // Handle 401 Unauthorized globally
    if (error.response && error.response.status === 401) {
      clearAuthData();
      if (window.location.pathname !== '/login' && window.location.pathname !== '/register') {
        window.location.href = '/login';
      }
    }
    return Promise.reject(error);
  }
);

// ── Auth ──────────────────────────────────────────────────
export const login = async (email: string, password: string) =>
  api.post<LoginResponse>('/auth/login', { email, password });

export const register = async (
  name: string,
  email: string,
  password: string,
  role: string = 'ROLE_CUSTOMER'
) => api.post('/auth/register', { name, email, password, role });

// ── Movies ────────────────────────────────────────────────
export const getMovies = async () => api.get<Movie[]>('/movies');
export const getMovieById = async (id: number) => api.get<Movie>(`/movies/${id}`);

// ── Theatres ──────────────────────────────────────────────
export const getTheatres = async () => api.get<Theatre[]>('/theatres');

// ── Shows ─────────────────────────────────────────────────
export const getShowsForMovie = async (movieId: number, date?: string) => {
  const params = date ? { date } : {};
  return api.get<Show[]>(`/shows/movie/${movieId}`, { params });
};

// ── Bookings ──────────────────────────────────────────────
export const createBooking = async (movieId: number, seats: string[], showDate: string, showTime?: string) =>
  api.post<Booking>('/bookings', { movieId, seats, showDate, showTime });

export const getMyBookings = async () => api.get<Booking[]>('/bookings/my');

export const getBookingsForMovie = async (movieId: number) =>
  api.get<Booking[]>(`/bookings/movie/${movieId}`);

/** Fetch list of booked seat labels for a movie on a given date (for real-time seat map) */
export const getBookedSeats = async (movieId: number, showDate?: string, showTime?: string) => {
  const date = showDate || new Date().toISOString().split('T')[0];
  const params: any = { showDate: date };
  if (showTime) params.showTime = showTime;
  return api.get<string[]>(`/bookings/seats/${movieId}`, { params });
};

// ── Admin ─────────────────────────────────────────────────
export const getAnalytics = async () => api.get<{total_movies: number, total_bookings: number, total_revenue: number, active_users: number}>('/admin/analytics');

// ── Auth helpers ──────────────────────────────────────────
export const saveAuthData = (data: LoginResponse) => {
  localStorage.setItem('authToken', data.token);
  localStorage.setItem('authEmail', data.email);
  localStorage.setItem('authName', data.name);
  localStorage.setItem('authRole', data.role);
};

export const clearAuthData = () => {
  localStorage.removeItem('authToken');
  localStorage.removeItem('authEmail');
  localStorage.removeItem('authName');
  localStorage.removeItem('authRole');
};

export const isAuthenticated = (): boolean =>
  !!localStorage.getItem('authToken');

export const getAuthName = (): string =>
  localStorage.getItem('authName') ?? '';

export const forgotPassword = async (email: string) =>
  api.post<{ message: string }>('/auth/forgot-password', { email });

export const resetPassword = async (token: string, newPassword: string) =>
  api.post<{ message: string }>('/auth/reset-password', { token, newPassword });

export default api;
