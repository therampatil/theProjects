"use client";

import React from "react";
import { motion } from "framer-motion";

interface CardProps {
  children: React.ReactNode;
  className?: string;
  hover?: boolean;
}

export default function Card({ children, className = "", hover = true }: CardProps) {
  const baseStyles =
    "bg-white/5 backdrop-blur-sm border border-white/10 rounded-2xl p-6 transition-all duration-300";

  const hoverStyles = hover
    ? "hover:bg-white/10 hover:border-accent/50 hover:shadow-xl hover:shadow-accent/10"
    : "";

  return (
    <motion.div
      className={`${baseStyles} ${hoverStyles} ${className}`}
      initial={{ opacity: 0, y: 20 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}
      transition={{ duration: 0.5 }}
    >
      {children}
    </motion.div>
  );
}
