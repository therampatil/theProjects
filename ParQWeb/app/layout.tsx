import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "ParQ - Smart Parking Solutions",
  description: "Find, reserve, and pay for parking in seconds. Your parking spot, guaranteed.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
