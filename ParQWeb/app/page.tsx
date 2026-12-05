import Navbar from "@/components/sections/Navbar";
import Hero from "@/components/sections/Hero";

export default function Home() {
  return (
    <main>
      <Navbar />
      <Hero />
      {/* Placeholder for next section */}
      <section id="next-section" className="min-h-screen bg-primary/50 flex items-center justify-center">
        <div className="text-center">
          <h2 className="text-4xl font-bold text-white mb-4">Next Section</h2>
          <p className="text-gray-400">Content continues here...</p>
        </div>
      </section>
    </main>
  );
}
