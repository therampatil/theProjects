"use client";

import React, { useState, useEffect } from "react";
import Container from "@/components/ui/Container";
import { motion } from "framer-motion";

export default function Navbar() {
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const handleScroll = () => {
      setScrolled(window.scrollY > 20);
    };

    window.addEventListener("scroll", handleScroll);
    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  return (
    <motion.nav
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-500 ${
        scrolled
          ? "bg-primary/80 backdrop-blur-xl border-b border-white/5"
          : "bg-transparent"
      }`}
      initial={{ y: -100, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ duration: 0.6, ease: "easeOut" }}
    >
      <Container>
        <div className="flex items-center justify-between h-20">
          {/* Logo */}
          <motion.a
            href="/"
            className="flex items-center space-x-3"
            whileHover={{ scale: 1.03 }}
            transition={{ duration: 0.2 }}
          >
            <div className="w-10 h-10 bg-gradient-to-br from-accent via-blue-500 to-secondary rounded-xl flex items-center justify-center font-bold text-xl shadow-lg shadow-accent/30">
              P
            </div>
            <span className="text-2xl font-bold text-white tracking-tight">ParQ</span>
          </motion.a>

          {/* Navigation Links */}
          <div className="hidden md:flex items-center space-x-10">
            <a
              href="#about"
              className="text-sm font-medium text-gray-400 hover:text-white transition-colors duration-300"
            >
              About
            </a>
            <a
              href="#features"
              className="text-sm font-medium text-gray-400 hover:text-white transition-colors duration-300"
            >
              Features
            </a>
            <a
              href="#contact"
              className="text-sm font-medium text-gray-400 hover:text-white transition-colors duration-300"
            >
              Contact
            </a>
          </div>
        </div>
      </Container>
    </motion.nav>
  );
}
