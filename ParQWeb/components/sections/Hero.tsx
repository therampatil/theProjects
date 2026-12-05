"use client";

import React, { useState } from "react";
import Container from "@/components/ui/Container";
import RoleCard from "@/components/ui/RoleCard";
import { motion, AnimatePresence } from "framer-motion";

export default function Hero() {
  const [selectedRole, setSelectedRole] = useState<string | null>(null);
  const [email, setEmail] = useState("");

  const handleRoleSelect = (role: string) => {
    setSelectedRole(role);
    // Smooth scroll to next section after animation
    setTimeout(() => {
      const nextSection = document.getElementById("next-section");
      nextSection?.scrollIntoView({ behavior: "smooth" });
    }, 800);
  };

  return (
    <section className="relative min-h-screen flex items-center justify-center overflow-hidden">
      {/* Background Pattern */}
      <div className="absolute inset-0 bg-primary">
        <div className="absolute inset-0 bg-[linear-gradient(rgba(59,130,246,0.03)_1px,transparent_1px),linear-gradient(90deg,rgba(59,130,246,0.03)_1px,transparent_1px)] bg-[size:64px_64px]" />
      </div>

      {/* Animated Gradient Orbs */}
      <motion.div
        className="absolute top-0 left-1/4 w-[600px] h-[600px] bg-accent/20 rounded-full blur-[120px]"
        animate={{
          scale: [1, 1.2, 1],
          x: [0, 50, 0],
          opacity: [0.2, 0.3, 0.2],
        }}
        transition={{
          duration: 12,
          repeat: Infinity,
          ease: "easeInOut",
        }}
      />
      <motion.div
        className="absolute bottom-0 right-1/4 w-[600px] h-[600px] bg-secondary/15 rounded-full blur-[120px]"
        animate={{
          scale: [1.2, 1, 1.2],
          x: [0, -50, 0],
          opacity: [0.3, 0.2, 0.3],
        }}
        transition={{
          duration: 12,
          repeat: Infinity,
          ease: "easeInOut",
        }}
      />

      {/* Floating Elements */}
      <motion.div
        className="absolute top-1/4 right-1/4 w-2 h-2 bg-accent/40 rounded-full"
        animate={{
          y: [0, -30, 0],
          opacity: [0.3, 0.6, 0.3],
        }}
        transition={{
          duration: 4,
          repeat: Infinity,
          ease: "easeInOut",
        }}
      />
      <motion.div
        className="absolute bottom-1/3 left-1/3 w-3 h-3 bg-secondary/30 rounded-full"
        animate={{
          y: [0, 40, 0],
          opacity: [0.2, 0.5, 0.2],
        }}
        transition={{
          duration: 5,
          repeat: Infinity,
          ease: "easeInOut",
          delay: 1,
        }}
      />

      <Container className="relative z-10 py-32">
        <AnimatePresence mode="wait">
          {!selectedRole ? (
            <motion.div
              key="selection"
              className="text-center max-w-6xl mx-auto"
              initial={{ opacity: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
              transition={{ duration: 0.4 }}
            >
              {/* Main Heading */}
              <motion.h1
                className="text-6xl md:text-7xl lg:text-8xl font-bold text-white mb-6 leading-[1.1] tracking-tight"
                initial={{ opacity: 0, y: 30 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.7, ease: "easeOut" }}
              >
                Parking, Finally{" "}
                <span className="bg-gradient-to-r from-accent via-blue-400 to-secondary bg-clip-text text-transparent">
                  Solved.
                </span>
              </motion.h1>

              {/* Subheadline */}
              <motion.p
                className="text-xl md:text-2xl text-gray-400 mb-16 max-w-3xl mx-auto font-light"
                initial={{ opacity: 0, y: 30 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.7, delay: 0.15, ease: "easeOut" }}
              >
                Find a spot in seconds or earn from your empty space — all in one app.
              </motion.p>

              {/* Role Selection Cards */}
              <motion.div
                className="grid md:grid-cols-2 gap-6 max-w-5xl mx-auto mb-12"
                initial={{ opacity: 0, y: 30 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.7, delay: 0.3, ease: "easeOut" }}
              >
                <RoleCard
                  title="I Need Parking"
                  description="Discover nearby parking spots instantly. No stress, no searching."
                  icon="car"
                  onClick={() => handleRoleSelect("driver")}
                  delay={0}
                />
                <RoleCard
                  title="I Have a Space"
                  description="Turn your empty parking space into income. Simple and secure."
                  icon="parking"
                  onClick={() => handleRoleSelect("owner")}
                  delay={0.1}
                />
              </motion.div>

              {/* Launching Soon Section */}
              <motion.div
                className="max-w-md mx-auto"
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.7, delay: 0.5, ease: "easeOut" }}
              >
                <div className="inline-flex items-center space-x-2 bg-gradient-to-r from-accent/10 to-secondary/10 backdrop-blur-sm border border-accent/20 rounded-full px-5 py-2.5 mb-6">
                  <span className="relative flex h-2.5 w-2.5">
                    <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-accent opacity-75"></span>
                    <span className="relative inline-flex rounded-full h-2.5 w-2.5 bg-accent"></span>
                  </span>
                  <span className="text-sm font-medium text-white">
                    Launching Soon
                  </span>
                </div>

                <form
                  onSubmit={(e) => {
                    e.preventDefault();
                    console.log("Email submitted:", email);
                  }}
                  className="flex flex-col sm:flex-row gap-3"
                >
                  <input
                    type="email"
                    placeholder="Enter your email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    className="flex-1 px-6 py-4 bg-white/5 backdrop-blur-sm border border-white/10 rounded-xl text-white placeholder-gray-500 focus:outline-none focus:border-accent/50 focus:ring-2 focus:ring-accent/20 transition-all duration-300"
                    required
                  />
                  <motion.button
                    type="submit"
                    className="px-8 py-4 bg-gradient-to-r from-accent to-blue-600 text-white font-semibold rounded-xl shadow-lg shadow-accent/30 hover:shadow-accent/50 transition-all duration-300"
                    whileHover={{ scale: 1.02 }}
                    whileTap={{ scale: 0.98 }}
                  >
                    Get Early Access
                  </motion.button>
                </form>
              </motion.div>
            </motion.div>
          ) : (
            <motion.div
              key="selected"
              className="text-center"
              initial={{ opacity: 0, scale: 0.9 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ duration: 0.5 }}
            >
              <h2 className="text-4xl font-bold text-white mb-4">
                Great choice! Let&apos;s get you started.
              </h2>
              <p className="text-xl text-gray-400">
                {selectedRole === "driver"
                  ? "Finding your perfect parking spot..."
                  : "Setting up your space listing..."}
              </p>
            </motion.div>
          )}
        </AnimatePresence>
      </Container>
    </section>
  );
}
