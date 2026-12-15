const configuredApiBaseUrl = import.meta.env.VITE_API_BASE_URL?.trim();

export const adminConfig = {
  apiBaseUrl: (configuredApiBaseUrl || "http://localhost:5174").replace(
    /\/+$/,
    "",
  ),
};
