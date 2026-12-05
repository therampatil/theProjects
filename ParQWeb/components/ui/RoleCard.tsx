"use client";

import React from "react";
import { motion } from "framer-motion";

interface RoleCardProps {
  title: string;
  description: string;
  icon: "car" | "parking";
  onClick: () => void;
  delay?: number;
}

const CarIcon = () => (
  <svg
    className="w-12 h-12"
    viewBox="0 0 24 24"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path
      d="M5 13L6.5 7H17.5L19 13M5 13V18H6M5 13H19M19 13V18H18M6 18V19H8V18M6 18H8M18 18V19H16V18M18 18H16M8 18H16"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    />
    <circle cx="7.5" cy="15.5" r="1.5" fill="currentColor" />
    <circle cx="16.5" cy="15.5" r="1.5" fill="currentColor" />
  </svg>
);

const ParkingIcon = () => (
  <svg
    className="w-12 h-12"
    viewBox="0 0 24 24"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path
      d="M12 2C8.13 2 5 5.13 5 9C5 13.17 9.42 18.92 11.24 21.11C11.64 21.59 12.37 21.59 12.77 21.11C14.58 18.92 19 13.17 19 9C19 5.13 15.87 2 12 2Z"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    />
    <path
      d="M12 11.5C13.3807 11.5 14.5 10.3807 14.5 9C14.5 7.61929 13.3807 6.5 12 6.5C10.6193 6.5 9.5 7.61929 9.5 9C9.5 10.3807 10.6193 11.5 12 11.5Z"
      fill="currentColor"
    />
    <text
      x="12"
      y="10.5"
      textAnchor="middle"
      className="text-[8px] font-bold"
      fill="#0B0F1A"
    >
      P
    </text>
  </svg>
);

export default function RoleCard({ title, description, icon, onClick, delay = 0 }: RoleCardProps) {
  const [isHovered, setIsHovered] = React.useState(false);

  return (
    <motion.div
      className="relative group cursor-pointer"
      initial={{ opacity: 0, y: 30 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6, delay, ease: "easeOut" }}
      onHoverStart={() => setIsHovered(true)}
      onHoverEnd={() => setIsHovered(false)}
      onClick={onClick}
    >
      {/* Glow Effect on Hover */}
      <motion.div
        className="absolute -inset-1 bg-gradient-to-r from-accent via-blue-500 to-secondary rounded-3xl opacity-0 blur-xl"
        animate={{
          opacity: isHovered ? 0.6 : 0,
        }}
        transition={{ duration: 0.3 }}
      />

      {/* Card */}
      <motion.div
        className="relative bg-gradient-to-br from-white/10 to-white/5 backdrop-blur-xl border border-white/10 rounded-3xl p-10 overflow-hidden"
        whileHover={{ scale: 1.02, y: -4 }}
        whileTap={{ scale: 0.98 }}
        transition={{ duration: 0.3, ease: "easeOut" }}
      >
        {/* Animated Background Gradient */}
        <motion.div
          className="absolute inset-0 bg-gradient-to-br from-accent/10 via-transparent to-secondary/10 opacity-0"
          animate={{
            opacity: isHovered ? 1 : 0,
          }}
          transition={{ duration: 0.3 }}
        />

        {/* Content */}
        <div className="relative z-10">
          {/* Icon */}
          <motion.div
            className={`inline-flex items-center justify-center w-20 h-20 mb-6 rounded-2xl bg-gradient-to-br ${
              icon === "car"
                ? "from-accent/20 to-blue-600/20 text-accent"
                : "from-secondary/20 to-green-600/20 text-secondary"
            }`}
            animate={{
              scale: isHovered ? 1.1 : 1,
              rotate: isHovered ? [0, -5, 5, 0] : 0,
            }}
            transition={{ duration: 0.4 }}
          >
            {icon === "car" ? <CarIcon /> : <ParkingIcon />}
          </motion.div>

          {/* Title */}
          <h3 className="text-3xl font-bold text-white mb-4 tracking-tight">
            {title}
          </h3>

          {/* Description */}
          <p className="text-lg text-gray-400 leading-relaxed">
            {description}
          </p>

          {/* Arrow Indicator */}
          <motion.div
            className="mt-8 flex items-center text-sm font-semibold"
            animate={{
              x: isHovered ? 4 : 0,
            }}
            transition={{ duration: 0.3 }}
          >
            <span
              className={`${
                icon === "car" ? "text-accent" : "text-secondary"
              }`}
            >
              Get Started
            </span>
            <svg
              className={`w-5 h-5 ml-2 ${
                icon === "car" ? "text-accent" : "text-secondary"
              }`}
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M17 8l4 4m0 0l-4 4m4-4H3"
              />
            </svg>
          </motion.div>
        </div>

        {/* Shine Effect */}
        <motion.div
          className="absolute inset-0 bg-gradient-to-r from-transparent via-white/5 to-transparent"
          initial={{ x: "-100%" }}
          animate={{
            x: isHovered ? "100%" : "-100%",
          }}
          transition={{ duration: 0.6, ease: "easeInOut" }}
        />
      </motion.div>
    </motion.div>
  );
}
