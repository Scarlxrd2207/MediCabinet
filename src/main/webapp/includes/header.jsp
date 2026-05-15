<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String title = request.getParameter("title");
    if (title == null) title = "MediRendezVous";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= title %> | MediRendezVous</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        /* ═══════════════════════════════════════════════════════════ */
        /*                     HEADER STYLES                          */
        /* ═══════════════════════════════════════════════════════════ */
        
        /* Reset & suppression des marges par défaut */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        .navbar {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 40%, #0f3460 100%);
            backdrop-filter: blur(8px);
            border-bottom: 1px solid rgba(102, 126, 234, 0.3);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
        }

        .nav-container {
            max-width: 1280px;
            margin: 0 auto;
            padding: 0.9rem 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 1rem;
        }

        /* Logo */
        .logo-area {
            display: flex;
            align-items: center;
            gap: 0.6rem;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .logo-area:hover {
            transform: translateY(-2px);
        }

        .logo-icon {
            background: linear-gradient(135deg, #667eea, #764ba2);
            width: 42px;
            height: 42px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
            color: white;
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.4);
            transition: all 0.3s ease;
        }

        .logo-area:hover .logo-icon {
            transform: scale(1.05);
            box-shadow: 0 8px 24px rgba(102, 126, 234, 0.6);
        }

        .logo-text {
            font-weight: 800;
            font-size: 1.3rem;
            background: linear-gradient(135deg, #a78bfa, #60a5fa, #34d399);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
            letter-spacing: -0.3px;
        }

        .logo-badge {
            font-size: 0.7rem;
            background: rgba(102, 126, 234, 0.2);
            padding: 2px 10px;
            border-radius: 40px;
            color: #a78bfa;
            font-weight: 600;
            margin-left: 6px;
            border: 1px solid rgba(102, 126, 234, 0.3);
        }

        /* Navigation links */
        .nav-links {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
            align-items: center;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 0.6rem 1.3rem;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
            color: rgba(255, 255, 255, 0.75);
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.08);
        }

        .nav-link i {
            font-size: 1rem;
            width: 20px;
            text-align: center;
            color: #a78bfa;
            transition: all 0.3s ease;
        }

        .nav-link:hover {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.2), rgba(118, 75, 162, 0.2));
            color: white;
            transform: translateY(-2px);
            border-color: rgba(102, 126, 234, 0.4);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.2);
        }

        .nav-link:hover i {
            transform: scale(1.1) rotate(-3deg);
            color: white;
        }

        /* Active page indicator - style premium */
        .nav-link.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border-color: transparent;
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }

        .nav-link.active i {
            color: white;
        }

        /* User / quick action area */
        .nav-actions {
            display: flex;
            gap: 0.8rem;
            align-items: center;
        }

        .icon-btn {
            background: linear-gradient(135deg, #667eea, #764ba2);
            border-radius: 50px;
            padding: 0.6rem 1.2rem;
            font-size: 0.85rem;
            font-weight: 600;
            color: white;
            text-decoration: none;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
            border: none;
            box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
        }

        .icon-btn i {
            font-size: 0.9rem;
            color: white;
        }

        .icon-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.5);
            background: linear-gradient(135deg, #7c8ef0, #8a5db8);
        }

        /* Particules flottantes pour le header (optionnel - cohérent avec index) */
        .navbar {
            position: relative;
            overflow: hidden;
        }

        .navbar::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -20%;
            width: 200px;
            height: 200px;
            background: radial-gradient(circle, rgba(102, 126, 234, 0.15), transparent);
            border-radius: 50%;
            pointer-events: none;
            animation: headerBlobFloat 12s ease-in-out infinite alternate;
        }

        .navbar::after {
            content: '';
            position: absolute;
            bottom: -50%;
            right: -10%;
            width: 180px;
            height: 180px;
            background: radial-gradient(circle, rgba(118, 75, 162, 0.12), transparent);
            border-radius: 50%;
            pointer-events: none;
            animation: headerBlobFloat 10s ease-in-out infinite alternate-reverse;
        }

        @keyframes headerBlobFloat {
            from { transform: translate(0, 0) scale(1); opacity: 0.5; }
            to { transform: translate(30px, 20px) scale(1.2); opacity: 0.8; }
        }

        /* Responsive */
        @media (max-width: 760px) {
            .nav-container {
                padding: 0.75rem 1.2rem;
            }
            .nav-links {
                order: 3;
                width: 100%;
                justify-content: center;
                gap: 0.4rem;
                margin-top: 0.5rem;
                border-top: 1px solid rgba(102, 126, 234, 0.2);
                padding-top: 0.75rem;
            }
            .nav-link {
                padding: 0.5rem 1rem;
                font-size: 0.85rem;
            }
            .logo-text {
                font-size: 1.1rem;
            }
            .logo-badge {
                display: none;
            }
            .nav-actions {
                gap: 0.4rem;
            }
            .icon-btn span {
                display: none;
            }
            .icon-btn {
                padding: 0.5rem 0.9rem;
            }
        }

        @media (max-width: 480px) {
            .nav-link span {
                display: none;
            }
            .nav-link i {
                margin: 0;
                font-size: 1.2rem;
            }
            .nav-link {
                padding: 0.5rem;
            }
            .nav-link.active {
                background: rgba(102, 126, 234, 0.3);
            }
            .nav-link.active span {
                display: inline;
                margin-left: 5px;
            }
        }
    </style>
</head>
<body>

<header class="navbar">
    <div class="nav-container">
        <!-- Logo / Accueil -->
        <a href="${pageContext.request.contextPath}/" class="logo-area">
            <div class="logo-icon">
                <i class="fas fa-stethoscope"></i>
            </div>
            <div>
                <span class="logo-text">MediRendezVous</span>
                <span class="logo-badge">cabinet+</span>
            </div>
        </a>

        <!-- Navigation principale -->
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/" class="nav-link <%= request.getServletPath().contains("index.jsp") || request.getServletPath().equals("/") ? "active" : "" %>">
                <i class="fas fa-home"></i> <span>Accueil</span>
            </a>
            <a href="${pageContext.request.contextPath}/PatientServlet?action=list" class="nav-link <%= request.getRequestURI().contains("PatientServlet") ? "active" : "" %>">
                <i class="fas fa-users"></i> <span>Patients</span>
            </a>
            <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="nav-link <%= request.getRequestURI().contains("MedecinServlet") ? "active" : "" %>">
                <i class="fas fa-user-md"></i> <span>Médecins</span>
            </a>
            <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="nav-link <%= request.getRequestURI().contains("RdvServlet") ? "active" : "" %>">
                <i class="fas fa-calendar-alt"></i> <span>Rendez-vous</span>
            </a>
        </div>

        <!-- Action rapide -->
        <div class="nav-actions">
            <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="icon-btn" title="Nouveau rendez-vous">
                <i class="fas fa-plus-circle"></i> <span>Nouveau RDV</span>
            </a>
        </div>
    </div>
</header>

<main>