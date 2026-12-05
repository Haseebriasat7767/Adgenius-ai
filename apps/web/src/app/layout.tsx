import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "AdGenius AI — Film Studio",
  description: "A multilingual filmmaking workspace powered by original AdGenius models.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
