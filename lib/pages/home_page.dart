import 'package:flutter/material.dart';
import '../widgets/bottom_navbar.dart';
import 'calculator_page.dart';
import 'portfolio_page.dart';
import 'prayer_times_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CalculatorPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PortfolioPage()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrayerTimesPage()),
            );
          }
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildProfileSection(),
              const SizedBox(height: 18),
              _buildRoleBadge(),
              const SizedBox(height: 16),
              const Text(
                'Alexandria iyah',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff1F2937),
                ),
              ),
              const SizedBox(height: 14),
              _buildDescription(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Icon(Icons.menu, color: Color(0xff0F766E), size: 26),
        const Text(
          'The Digital Atelier',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xff0F766E),
          ),
        ),
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xff0F766E),
          child: Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildProfileSection() {
    return Stack(
      children: [
        Container(
          width: 125,
          height: 155,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            image: const DecorationImage(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=800&auto=format&fit=crop',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: -6,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xff0F766E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.verified, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xffD7EAFE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'CREATIVE DIRECTOR',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Color(0xff334155),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(
            color: Color(0xff99F6E4),
            width: 3,
          ),
        ),
      ),
      child: const Text(
        'Architecting digital experiences at the intersection of aesthetic precision and functional clarity. Dedicated to the "Atelier" philosophy of curated design.',
        style: TextStyle(
          fontSize: 15,
          height: 1.8,
          color: Color(0xff4B5563),
        ),
      ),
    );
  }
}