import 'dart:js_interop';

import 'package:web/web.dart' as web;

void main() {
  // Initialize all interactive features
  _initScrollAnimations();
  _initNavbarScroll();
  _initMobileMenu();
  _initSmoothScroll();
}

/// Initialize scroll-based fade-in animations using Intersection Observer
void _initScrollAnimations() {
  final elements = web.document.querySelectorAll('.fade-in-element');

  if (elements.length == 0) return;

  // Create an Intersection Observer callback
  void handleIntersection(
    JSArray<web.IntersectionObserverEntry> entries,
    web.IntersectionObserver observer,
  ) {
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (entry.isIntersecting) {
        final element = entry.target;

        // Parse animation delay from inline style
        final style = element.getAttribute('style') ?? '';
        final delay = _parseAnimationDelay(style);

        // Add visible class with delay using Future.delayed
        Future.delayed(Duration(milliseconds: delay), () {
          element.classList.add('visible');
        });

        // Stop observing once animated
        observer.unobserve(element);
      }
    }
  }

  // Create observer with options
  final options = web.IntersectionObserverInit(
    threshold: 0.1.toJS,
    rootMargin: '0px 0px -50px 0px',
  );

  final observer = web.IntersectionObserver(handleIntersection.toJS, options);

  // Observe all fade-in elements
  for (var i = 0; i < elements.length; i++) {
    final node = elements.item(i);
    if (node != null && node.isA<web.Element>()) {
      observer.observe(node as web.Element);
    }
  }
}

/// Parse animation delay from inline style
int _parseAnimationDelay(String style) {
  final regex = RegExp(r'animation-delay:\s*([\d.]+)s');
  final match = regex.firstMatch(style);
  if (match != null) {
    final seconds = double.tryParse(match.group(1) ?? '0') ?? 0;
    return (seconds * 1000).toInt();
  }
  return 0;
}

/// Add background blur to navbar on scroll
void _initNavbarScroll() {
  final navbar = web.document.getElementById('navbar');
  if (navbar == null) return;

  void onScroll(web.Event event) {
    if (web.window.scrollY > 50) {
      navbar.classList.add('scrolled');
    } else {
      navbar.classList.remove('scrolled');
    }
  }

  web.window.addEventListener('scroll', onScroll.toJS);
}

/// Toggle mobile menu
void _initMobileMenu() {
  final menuBtn = web.document.getElementById('mobile-menu-btn');
  final mobileMenu = web.document.getElementById('mobile-menu');

  if (menuBtn == null || mobileMenu == null) return;

  void toggleMenu(web.Event event) {
    mobileMenu.classList.toggle('hidden');
  }

  menuBtn.addEventListener('click', toggleMenu.toJS);

  // Close menu when clicking a link
  final menuLinks = mobileMenu.querySelectorAll('a');
  for (var i = 0; i < menuLinks.length; i++) {
    final link = menuLinks.item(i)!;
    void closeMenu(web.Event event) {
      mobileMenu.classList.add('hidden');
    }

    link.addEventListener('click', closeMenu.toJS);
  }
}

/// Smooth scroll to sections when clicking nav links
void _initSmoothScroll() {
  final navLinks = web.document.querySelectorAll('a[href^="#"]');

  for (var i = 0; i < navLinks.length; i++) {
    final link = navLinks.item(i)! as web.HTMLAnchorElement;

    void handleClick(web.Event event) {
      final href = link.getAttribute('href');
      if (href == null || href == '#') return;

      final targetId = href.substring(1);
      final target = web.document.getElementById(targetId);

      if (target != null) {
        event.preventDefault();
        target.scrollIntoView(
          web.ScrollIntoViewOptions(behavior: 'smooth', block: 'start'),
        );
      }
    }

    link.addEventListener('click', handleClick.toJS);
  }
}
